'use strict';

const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { URL } = require('url');

const SEED_DIR = path.join(__dirname, 'seed');
const COLLECTIONS = ['games', 'publishers', 'genres', 'designers', 'members'];

const VALID_ROLES = new Set(['member', 'staff', 'admin']);
const REFRESH_TTL_MS = 7 * 24 * 60 * 60 * 1000;

function parseArgs() {
  const envPort = Number.parseInt(process.env.PORT || '', 10);
  const config = {
    port: Number.isFinite(envPort) ? envPort : 8080,
    origins: ['*'],
    host: process.env.HOST || '0.0.0.0',
    ttl: 900,
  };
  if (process.env.CORS_ORIGIN) {
    config.origins = process.env.CORS_ORIGIN.split(',')
      .map((s) => s.trim())
      .filter(Boolean);
  }
  for (let i = 2; i < process.argv.length; i++) {
    const arg = process.argv[i];
    if (arg === '--port' && process.argv[i + 1]) {
      config.port = Number.parseInt(process.argv[++i], 10);
    } else if (arg === '--origin' && process.argv[i + 1]) {
      config.origins = process.argv[++i]
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);
    } else if (arg === '--host' && process.argv[i + 1]) {
      config.host = process.argv[++i];
    } else if (arg === '--ttl' && process.argv[i + 1]) {
      config.ttl = Number.parseInt(process.argv[++i], 10);
    } else if (arg.startsWith('--port=')) {
      config.port = Number.parseInt(arg.slice('--port='.length), 10);
    } else if (arg.startsWith('--origin=')) {
      config.origins = arg
        .slice('--origin='.length)
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);
    } else if (arg.startsWith('--host=')) {
      config.host = arg.slice('--host='.length);
    } else if (arg.startsWith('--ttl=')) {
      config.ttl = Number.parseInt(arg.slice('--ttl='.length), 10);
    }
  }
  if (!Number.isFinite(config.ttl) || config.ttl < 1) {
    config.ttl = 900;
  }
  if (!config.origins.length) {
    config.origins = ['*'];
  }
  return config;
}

function resolveCorsOrigin(req, allowedOrigins) {
  const requestOrigin = req.headers.origin;
  if (allowedOrigins.includes('*')) {
    return requestOrigin || '*';
  }
  if (requestOrigin && allowedOrigins.includes(requestOrigin)) {
    return requestOrigin;
  }
  return allowedOrigins[0];
}

function loadSeed() {
  const store = {};
  const counters = {};
  for (const col of COLLECTIONS) {
    const file = path.join(SEED_DIR, `${col}.json`);
    const items = JSON.parse(fs.readFileSync(file, 'utf8'));
    store[col] = items.map((item) => structuredClone(item));
    const maxId = items.reduce((m, it) => Math.max(m, it.id || 0), 0);
    counters[col] = maxId;
  }
  return { store, counters };
}

const { store, counters } = loadSeed();

function loadUsers() {
  const file = path.join(SEED_DIR, 'users.json');
  const items = JSON.parse(fs.readFileSync(file, 'utf8'));
  return items.map((u) => structuredClone(u));
}

let users = loadUsers();
let userCounter = users.reduce((m, u) => Math.max(m, u.id || 0), 0);
const accessTokens = new Map();
const refreshTokens = new Map();
const loans = [];
let loanCounter = 0;

function randomToken() {
  return crypto.randomBytes(32).toString('base64url');
}

function publicUser(u) {
  return {
    id: u.id,
    username: u.username,
    displayName: u.displayName,
    role: u.role,
  };
}

function findUserByUsername(username) {
  const norm = (username || '').trim().toLowerCase();
  return users.find((u) => u.username.toLowerCase() === norm) || null;
}

function findUserById(id) {
  return users.find((u) => u.id === id) || null;
}

function purgeExpiredToken(map, token) {
  const entry = map.get(token);
  if (!entry) return null;
  if (Date.now() > entry.exp) {
    map.delete(token);
    return null;
  }
  return entry;
}

function authenticateRequest(req) {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Bearer ')) {
    return null;
  }
  const token = auth.slice('Bearer '.length).trim();
  const entry = purgeExpiredToken(accessTokens, token);
  if (!entry) {
    return null;
  }
  return findUserById(entry.userId);
}

function issueTokenPair(userId, config) {
  const accessToken = randomToken();
  const refreshToken = randomToken();
  const now = Date.now();
  accessTokens.set(accessToken, { userId, exp: now + config.ttl * 1000 });
  refreshTokens.set(refreshToken, { userId, exp: now + REFRESH_TTL_MS });
  return { accessToken, refreshToken };
}

function validateRegistrationPassword(password) {
  const errors = {};
  const pwd = password == null ? '' : String(password);
  if (pwd.length < 8) {
    errors.password = 'Пароль: минимум 8 символов';
    return errors;
  }
  const parts = [];
  if (!/\d/.test(pwd)) {
    parts.push('нужна цифра');
  }
  if (!/[^A-Za-z0-9]/.test(pwd)) {
    parts.push('нужен спецсимвол');
  }
  if (parts.length > 0) {
    errors.password = `Пароль: ${parts.join(', ')}`;
  }
  return errors;
}

function isStaffOrAdmin(user) {
  return user.role === 'staff' || user.role === 'admin';
}

function isAdmin(user) {
  return user.role === 'admin';
}

function forbid(logAndSend, message) {
  logAndSend(403, { message: message || 'Недостаточно прав' });
}

function collectionMutationAllowed(col, method, rest, subParts, sp, user) {
  if (method === 'GET') {
    return true;
  }
  const hard = isTruthyParam(sp.get('hard'));

  if (col === 'games' && method === 'POST' && subParts.length === 2 && subParts[1] === 'checkout') {
    return isStaffOrAdmin(user);
  }

  if (method === 'POST' && subParts[1] === 'restore') {
    return isAdmin(user);
  }

  if (method === 'DELETE' && hard) {
    return isAdmin(user);
  }

  if (method === 'POST' && rest === 'bulk-delete') {
    return isStaffOrAdmin(user);
  }

  if (method === 'POST' || method === 'PUT' || method === 'DELETE') {
    return isStaffOrAdmin(user);
  }

  return true;
}

function nextId(col) {
  counters[col] += 1;
  return counters[col];
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    req.on('data', (chunk) => chunks.push(chunk));
    req.on('end', () => {
      const raw = Buffer.concat(chunks).toString('utf8');
      if (!raw.trim()) {
        resolve(null);
        return;
      }
      try {
        resolve(JSON.parse(raw));
      } catch {
        reject(new Error('Invalid JSON body'));
      }
    });
    req.on('error', reject);
  });
}

function delay(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function stripDebugParams(searchParams) {
  const debug = {
    delayMs: 0,
    failStatus: null,
  };
  if (searchParams.has('__delay')) {
    debug.delayMs = Number.parseInt(searchParams.get('__delay'), 10) || 0;
    searchParams.delete('__delay');
  }
  if (searchParams.has('__fail')) {
    debug.failStatus = Number.parseInt(searchParams.get('__fail'), 10);
    searchParams.delete('__fail');
  }
  return debug;
}

function corsHeaders(origin) {
  return {
    'Access-Control-Allow-Origin': origin,
    'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    'Access-Control-Max-Age': '86400',
  };
}

function send(res, status, body, origin, extraHeaders = {}) {
  const payload =
    body === undefined || body === null || body === ''
      ? ''
      : typeof body === 'string'
        ? body
        : JSON.stringify(body);
  const headers = {
    'Content-Type': 'application/json; charset=utf-8',
    ...corsHeaders(origin),
    ...extraHeaders,
  };
  if (payload !== '') {
    headers['Content-Length'] = Buffer.byteLength(payload);
  }
  res.writeHead(status, headers);
  res.end(payload);
}

function notFound(res, origin) {
  send(res, 404, { message: 'Not found' }, origin);
}

function isTruthyParam(v) {
  return v === 'true' || v === '1' || v === 'yes';
}

function compareValues(a, b) {
  if (a == null && b == null) return 0;
  if (a == null) return -1;
  if (b == null) return 1;
  if (typeof a === 'string' && typeof b === 'string') {
    return a.localeCompare(b, 'ru');
  }
  if (a < b) return -1;
  if (a > b) return 1;
  return 0;
}

function getNested(obj, field) {
  if (field.includes('.')) {
    return field.split('.').reduce((o, k) => (o == null ? undefined : o[k]), obj);
  }
  return obj[field];
}

function paginateList(items, searchParams) {
  const page = Math.max(1, Number.parseInt(searchParams.get('page') || '1', 10));
  const size = Math.max(1, Math.min(100, Number.parseInt(searchParams.get('size') || '20', 10)));
  const sortRaw = searchParams.get('sort');
  let sorted = [...items];
  if (sortRaw) {
    const [field, dir = 'asc'] = sortRaw.split(',').map((s) => s.trim());
    const direction = dir.toLowerCase() === 'desc' ? -1 : 1;
    sorted.sort((a, b) => compareValues(getNested(a, field), getNested(b, field)) * direction);
  }
  const total = sorted.length;
  const start = (page - 1) * size;
  const pageItems = sorted.slice(start, start + size);
  return { items: pageItems, page, size, total };
}

function filterGames(items, sp) {
  let list = items;
  const includeDeleted = isTruthyParam(sp.get('includeDeleted'));
  if (!includeDeleted) {
    list = list.filter((g) => !g.deletedAt);
  }
  const genreId = sp.get('genreId');
  if (genreId) {
    const gid = Number.parseInt(genreId, 10);
    list = list.filter((g) => (g.genreIds || []).includes(gid));
  }
  const publisherId = sp.get('publisherId');
  if (publisherId) {
    const pid = Number.parseInt(publisherId, 10);
    list = list.filter((g) => g.publisherId === pid);
  }
  const designerId = sp.get('designerId');
  if (designerId) {
    const did = Number.parseInt(designerId, 10);
    list = list.filter((g) => (g.designerIds || []).includes(did));
  }
  const yearFrom = sp.get('yearFrom');
  if (yearFrom) {
    const yf = Number.parseInt(yearFrom, 10);
    list = list.filter((g) => g.year >= yf);
  }
  const yearTo = sp.get('yearTo');
  if (yearTo) {
    const yt = Number.parseInt(yearTo, 10);
    list = list.filter((g) => g.year <= yt);
  }
  const search = (sp.get('search') || '').trim().toLowerCase();
  if (search) {
    list = list.filter(
      (g) =>
        (g.title || '').toLowerCase().includes(search) ||
        (g.sku || '').toLowerCase().includes(search),
    );
  }
  return list;
}

function filterPublishers(items, sp) {
  let list = items;
  if (!isTruthyParam(sp.get('includeDeleted'))) {
    list = list.filter((p) => !p.deletedAt);
  }
  const country = sp.get('country');
  if (country) {
    list = list.filter((p) => p.country === country);
  }
  const foundedFrom = sp.get('foundedFrom');
  if (foundedFrom) {
    const y = Number.parseInt(foundedFrom, 10);
    list = list.filter((p) => p.foundedYear >= y);
  }
  const foundedTo = sp.get('foundedTo');
  if (foundedTo) {
    const y = Number.parseInt(foundedTo, 10);
    list = list.filter((p) => p.foundedYear <= y);
  }
  const search = (sp.get('search') || '').trim().toLowerCase();
  if (search) {
    list = list.filter(
      (p) =>
        (p.name || '').toLowerCase().includes(search) ||
        (p.country || '').toLowerCase().includes(search),
    );
  }
  return list;
}

function filterDesigners(items, sp) {
  let list = items;
  if (!isTruthyParam(sp.get('includeDeleted'))) {
    list = list.filter((d) => !d.deletedAt);
  }
  const country = sp.get('country');
  if (country) {
    list = list.filter((d) => d.country === country);
  }
  const search = (sp.get('search') || '').trim().toLowerCase();
  if (search) {
    list = list.filter(
      (d) =>
        `${d.firstName} ${d.lastName}`.toLowerCase().includes(search) ||
        (d.country || '').toLowerCase().includes(search) ||
        (d.email || '').toLowerCase().includes(search),
    );
  }
  return list;
}

function filterGenres(items, sp) {
  let list = items;
  if (!isTruthyParam(sp.get('includeDeleted'))) {
    list = list.filter((g) => !g.deletedAt);
  }
  const search = (sp.get('search') || '').trim().toLowerCase();
  if (search) {
    list = list.filter((g) => (g.name || '').toLowerCase().includes(search));
  }
  return list;
}

function filterMembers(items, sp) {
  let list = items;
  if (!isTruthyParam(sp.get('includeDeleted'))) {
    list = list.filter((m) => !m.deletedAt);
  }
  const status = sp.get('status');
  if (status) {
    list = list.filter((m) => m.card && m.card.status === status);
  }
  const search = (sp.get('search') || '').trim().toLowerCase();
  if (search) {
    list = list.filter(
      (m) =>
        `${m.firstName} ${m.lastName}`.toLowerCase().includes(search) ||
        (m.email || '').toLowerCase().includes(search),
    );
  }
  return list;
}

const listFilters = {
  games: filterGames,
  publishers: filterPublishers,
  designers: filterDesigners,
  genres: filterGenres,
  members: filterMembers,
};

function findById(col, id, includeDeleted = false) {
  const item = store[col].find((it) => it.id === id);
  if (!item) return null;
  if (!includeDeleted && item.deletedAt) return null;
  return item;
}

function gamesCountForPublisher(publisherId) {
  return store.games.filter((g) => !g.deletedAt && g.publisherId === publisherId).length;
}

function skuExists(sku, excludingId) {
  if (!sku) return false;
  const norm = sku.trim().toLowerCase();
  return store.games.some(
    (g) => g.sku && g.sku.toLowerCase() === norm && g.id !== excludingId,
  );
}

function emailExists(col, email, excludingId) {
  if (!email) return false;
  const norm = email.trim().toLowerCase();
  return store[col].some(
    (it) => it.email && it.email.toLowerCase() === norm && it.id !== excludingId,
  );
}

function validateGame(body, id) {
  const errors = {};
  if (!body.title || !String(body.title).trim()) {
    errors.title = 'Название обязательно';
  }
  if (!body.sku || !String(body.sku).trim()) {
    errors.sku = 'SKU обязателен';
  } else if (skuExists(body.sku, id)) {
    errors.sku = 'Игра с таким SKU уже существует';
  }
  if (body.publisherId == null) {
    errors.publisherId = 'publisherId обязателен';
  }
  return errors;
}

function validatePublisher(body) {
  const errors = {};
  if (!body.name || !String(body.name).trim()) {
    errors.name = 'Название обязательно';
  }
  if (!body.country || !String(body.country).trim()) {
    errors.country = 'Страна обязательна';
  }
  if (body.foundedYear == null) {
    errors.foundedYear = 'Год основания обязателен';
  }
  return errors;
}

function validateGenre(body) {
  const errors = {};
  if (!body.name || !String(body.name).trim()) {
    errors.name = 'Название обязательно';
  }
  return errors;
}

function validateDesigner(body, id) {
  const errors = {};
  if (!body.firstName || !String(body.firstName).trim()) {
    errors.firstName = 'Имя обязательно';
  }
  if (!body.lastName || !String(body.lastName).trim()) {
    errors.lastName = 'Фамилия обязательна';
  }
  if (!body.email || !String(body.email).trim()) {
    errors.email = 'Email обязателен';
  } else if (emailExists('designers', body.email, id)) {
    errors.email = 'Дизайнер с таким email уже существует';
  }
  return errors;
}

function validateMember(body, id) {
  const errors = {};
  if (!body.firstName || !String(body.firstName).trim()) {
    errors.firstName = 'Имя обязательно';
  }
  if (!body.lastName || !String(body.lastName).trim()) {
    errors.lastName = 'Фамилия обязательна';
  }
  if (!body.email || !String(body.email).trim()) {
    errors.email = 'Email обязателен';
  } else if (emailExists('members', body.email, id)) {
    errors.email = 'Участник с таким email уже существует';
  }
  if (!body.card || !body.card.number) {
    errors.card = 'Данные карты обязательны';
  }
  return errors;
}

const validators = {
  games: validateGame,
  publishers: validatePublisher,
  genres: validateGenre,
  designers: validateDesigner,
  members: validateMember,
};

function mergeUpdate(existing, body) {
  const merged = { ...existing, ...body, id: existing.id };
  if (existing.card && body.card) {
    merged.card = { ...existing.card, ...body.card };
  }
  return merged;
}

function defaultGame(body, id) {
  return {
    id,
    title: body.title,
    sku: body.sku,
    year: body.year ?? 2000,
    minPlayers: body.minPlayers ?? 1,
    maxPlayers: body.maxPlayers ?? 4,
    playTimeMinutes: body.playTimeMinutes ?? 60,
    ageFrom: body.ageFrom ?? 8,
    complexity: body.complexity ?? 2,
    publisherId: body.publisherId,
    genreIds: body.genreIds ?? [],
    designerIds: body.designerIds ?? [],
    stockTotal: body.stockTotal ?? 0,
    stockAvailable: body.stockAvailable ?? body.stockTotal ?? 0,
    deletedAt: null,
  };
}

function defaultPublisher(body, id) {
  return {
    id,
    name: body.name,
    country: body.country,
    foundedYear: body.foundedYear,
    city: body.city ?? '',
    website: body.website ?? '',
    deletedAt: null,
  };
}

function defaultGenre(body, id) {
  return {
    id,
    name: body.name,
    description: body.description ?? '',
    deletedAt: null,
  };
}

function defaultDesigner(body, id) {
  return {
    id,
    firstName: body.firstName,
    lastName: body.lastName,
    country: body.country ?? '',
    email: body.email,
    bio: body.bio ?? '',
    deletedAt: null,
  };
}

function defaultMember(body, id) {
  const now = new Date().toISOString();
  const card = body.card || {};
  return {
    id,
    firstName: body.firstName,
    lastName: body.lastName,
    email: body.email,
    phone: body.phone ?? '',
    card: {
      number: card.number,
      issuedAt: card.issuedAt ?? now,
      expiresAt: card.expiresAt ?? now,
      status: card.status ?? 'active',
    },
    deletedAt: null,
  };
}

const factories = {
  games: defaultGame,
  publishers: defaultPublisher,
  genres: defaultGenre,
  designers: defaultDesigner,
  members: defaultMember,
};

async function handleAuthRequest(req, res, method, pathname, config, logAndSend) {
  const sub = pathname.slice('/api/auth/'.length);

  if (method === 'POST' && sub === 'register') {
    let body;
    try {
      body = await readBody(req);
    } catch {
      logAndSend(400, { message: 'Invalid JSON body' });
      return;
    }
    const errors = {};
    const username = body?.username == null ? '' : String(body.username).trim();
    const password = body?.password == null ? '' : String(body.password);
    if (!username) {
      errors.username = 'Имя пользователя обязательно';
    } else if (findUserByUsername(username)) {
      errors.username = 'Имя пользователя уже занято';
    }
    Object.assign(errors, validateRegistrationPassword(password));
    if (Object.keys(errors).length > 0) {
      logAndSend(422, { message: 'Validation failed', errors });
      return;
    }
    userCounter += 1;
    const user = {
      id: userCounter,
      username,
      password,
      displayName:
        body.displayName != null && String(body.displayName).trim()
          ? String(body.displayName).trim()
          : username,
      role: 'member',
    };
    users.push(user);
    const tokens = issueTokenPair(user.id, config);
    logAndSend(201, { ...tokens, user: publicUser(user) });
    return;
  }

  if (method === 'POST' && sub === 'login') {
    let body;
    try {
      body = await readBody(req);
    } catch {
      logAndSend(400, { message: 'Invalid JSON body' });
      return;
    }
    const user = findUserByUsername(body?.username);
    if (!user || user.password !== body?.password) {
      logAndSend(401, { message: 'Неверный логин или пароль' });
      return;
    }
    const tokens = issueTokenPair(user.id, config);
    logAndSend(200, { ...tokens, user: publicUser(user) });
    return;
  }

  if (method === 'POST' && sub === 'refresh') {
    let body;
    try {
      body = await readBody(req);
    } catch {
      logAndSend(400, { message: 'Invalid JSON body' });
      return;
    }
    const refreshToken = body?.refreshToken;
    const entry = refreshToken ? purgeExpiredToken(refreshTokens, refreshToken) : null;
    if (!entry) {
      logAndSend(401, { message: 'Неверный или просроченный refresh-токен' });
      return;
    }
    const user = findUserById(entry.userId);
    if (!user) {
      refreshTokens.delete(refreshToken);
      logAndSend(401, { message: 'Неверный или просроченный refresh-токен' });
      return;
    }
    refreshTokens.delete(refreshToken);
    const tokens = issueTokenPair(user.id, config);
    logAndSend(200, { ...tokens, user: publicUser(user) });
    return;
  }

  if (method === 'POST' && sub === 'logout') {
    let body = null;
    try {
      body = await readBody(req);
    } catch {
      body = null;
    }
    if (body?.refreshToken) {
      refreshTokens.delete(body.refreshToken);
    }
    logAndSend(200, { ok: true });
    return;
  }

  if (method === 'GET' && sub === 'me') {
    const user = authenticateRequest(req);
    if (!user) {
      logAndSend(401, { message: 'Требуется авторизация' });
      return;
    }
    logAndSend(200, publicUser(user));
    return;
  }

  logAndSend(404, { message: 'Not found' });
}

function countActive(col) {
  return store[col].filter((it) => !it.deletedAt).length;
}

async function handleRequest(req, res, config) {
  const origin = resolveCorsOrigin(req, config.origins);
  const method = req.method || 'GET';
  const url = new URL(req.url || '/', `http://${req.headers.host || 'localhost'}`);
  const pathname = url.pathname;

  const sp = new URLSearchParams(url.searchParams.toString());
  const debug = stripDebugParams(sp);

  const logAndSend = (status, body) => {
    console.log(method, pathname, status);
    send(res, status, body, origin);
  };

  if (method === 'OPTIONS') {
    console.log(method, pathname, 204);
    res.writeHead(204, corsHeaders(origin));
    res.end();
    return;
  }

  if (debug.delayMs > 0) {
    await delay(debug.delayMs);
  }

  if (debug.failStatus != null) {
    if (debug.failStatus === 422) {
      logAndSend(422, {
        message: 'Forced failure',
        errors: {
          title: 'Пример ошибки валидации',
          sku: 'Дубликат SKU (тест)',
          email: 'Email уже занят (тест)',
        },
      });
      return;
    }
    logAndSend(debug.failStatus, { message: 'Forced failure' });
    return;
  }

  if (method === 'GET' && pathname === '/api/__health') {
    logAndSend(200, { status: 'ok' });
    return;
  }

  if (pathname.startsWith('/api/auth/')) {
    await handleAuthRequest(req, res, method, pathname, config, logAndSend);
    return;
  }

  if (!pathname.startsWith('/api/')) {
    logAndSend(404, { message: 'Not found' });
    return;
  }

  const user = authenticateRequest(req);
  if (!user) {
    logAndSend(401, { message: 'Требуется авторизация' });
    return;
  }

  if (method === 'GET' && pathname === '/api/me/profile') {
    logAndSend(200, publicUser(user));
    return;
  }

  if (method === 'GET' && pathname === '/api/me/loans') {
    const items = loans
      .filter((l) => l.userId === user.id)
      .map((l) => ({
        ...l,
        game: findById('games', l.gameId, true),
      }));
    logAndSend(200, { items });
    return;
  }

  const adminStatsPaths = new Set(['/api/stats', '/api/admin/stats']);
  if (method === 'GET' && adminStatsPaths.has(pathname)) {
    if (!isAdmin(user)) {
      forbid(logAndSend);
      return;
    }
    logAndSend(200, {
      games: countActive('games'),
      publishers: countActive('publishers'),
      genres: countActive('genres'),
      designers: countActive('designers'),
      members: countActive('members'),
      users: users.length,
    });
    return;
  }

  const adminUsersPaths = new Set(['/api/users', '/api/admin/users']);
  if (method === 'GET' && adminUsersPaths.has(pathname)) {
    if (!isAdmin(user)) {
      forbid(logAndSend);
      return;
    }
    logAndSend(200, { items: users.map(publicUser) });
    return;
  }

  const userRoleMatch = pathname.match(/^\/api\/(?:admin\/)?users\/(\d+)\/role$/);
  if ((method === 'PUT' || method === 'PATCH') && userRoleMatch) {
    if (!isAdmin(user)) {
      forbid(logAndSend);
      return;
    }
    const targetId = Number.parseInt(userRoleMatch[1], 10);
    const target = findUserById(targetId);
    if (!target) {
      logAndSend(404, { message: 'Not found' });
      return;
    }
    let body;
    try {
      body = await readBody(req);
    } catch {
      logAndSend(400, { message: 'Invalid JSON body' });
      return;
    }
    const role = body?.role;
    if (!role || !VALID_ROLES.has(role)) {
      logAndSend(422, {
        message: 'Validation failed',
        errors: { role: 'Роль должна быть member, staff или admin' },
      });
      return;
    }
    target.role = role;
    logAndSend(200, publicUser(target));
    return;
  }

  const apiMatch = pathname.match(/^\/api\/([^/]+)(?:\/(.*))?$/);
  if (!apiMatch) {
    logAndSend(404, { message: 'Not found' });
    return;
  }

  const col = apiMatch[1];
  const rest = apiMatch[2] || '';

  if (!COLLECTIONS.includes(col)) {
    logAndSend(404, { message: 'Not found' });
    return;
  }

  const subParts = rest.split('/').filter(Boolean);

  if (!collectionMutationAllowed(col, method, rest, subParts, sp, user)) {
    forbid(logAndSend);
    return;
  }

  // Special routes (before generic :id)
  if (col === 'games' && method === 'GET' && rest === 'sku-exists') {
    const sku = sp.get('sku') || '';
    const excludingId = Number.parseInt(sp.get('excludingId') || '0', 10) || null;
    logAndSend(200, { exists: skuExists(sku, excludingId) });
    return;
  }

  if (col === 'designers' && method === 'GET' && rest === 'email-exists') {
    const email = sp.get('email') || '';
    const excludingId = Number.parseInt(sp.get('excludingId') || '0', 10) || null;
    logAndSend(200, { exists: emailExists('designers', email, excludingId) });
    return;
  }

  if (col === 'members' && method === 'GET' && rest === 'email-exists') {
    const email = sp.get('email') || '';
    const excludingId = Number.parseInt(sp.get('excludingId') || '0', 10) || null;
    logAndSend(200, { exists: emailExists('members', email, excludingId) });
    return;
  }

  if (col === 'publishers' && method === 'GET' && subParts.length === 2 && subParts[1] === 'games-count') {
    const pid = Number.parseInt(subParts[0], 10);
    if (Number.isNaN(pid)) {
      logAndSend(400, { message: 'Invalid id' });
      return;
    }
    logAndSend(200, { count: gamesCountForPublisher(pid) });
    return;
  }

  if (col === 'games' && method === 'POST' && subParts.length === 2 && subParts[1] === 'checkout') {
    const gid = Number.parseInt(subParts[0], 10);
    const game = findById('games', gid, true);
    if (!game) {
      logAndSend(404, { message: 'Not found' });
      return;
    }
    if (game.deletedAt) {
      logAndSend(404, { message: 'Not found' });
      return;
    }
    if (game.stockAvailable < 1) {
      logAndSend(409, { message: 'Нет свободных экземпляров' });
      return;
    }
    let body = null;
    try {
      body = await readBody(req);
    } catch {
      logAndSend(400, { message: 'Invalid JSON body' });
      return;
    }
    const loanUserId = body?.userId ?? body?.memberUserId ?? null;
    game.stockAvailable -= 1;
    if (loanUserId != null) {
      const uid = Number.parseInt(loanUserId, 10);
      if (!Number.isNaN(uid) && findUserById(uid)) {
        loanCounter += 1;
        loans.push({
          id: loanCounter,
          userId: uid,
          gameId: gid,
          checkedOutAt: new Date().toISOString(),
        });
      }
    }
    logAndSend(200, game);
    return;
  }

  if (method === 'POST' && rest === 'bulk-delete') {
    let body;
    try {
      body = await readBody(req);
    } catch {
      logAndSend(400, { message: 'Invalid JSON body' });
      return;
    }
    const ids = Array.isArray(body?.ids) ? body.ids.map((x) => Number.parseInt(x, 10)) : [];
    const now = new Date().toISOString();
    let deleted = 0;
    for (const id of ids) {
      const item = store[col].find((it) => it.id === id);
      if (item && !item.deletedAt) {
        item.deletedAt = now;
        deleted += 1;
      }
    }
    logAndSend(200, { deleted });
    return;
  }

  if (method === 'GET' && subParts.length === 0) {
    const filtered = listFilters[col](store[col], sp);
    const result = paginateList(filtered, sp);
    logAndSend(200, result);
    return;
  }

  if (method === 'POST' && subParts.length === 0) {
    let body;
    try {
      body = await readBody(req);
    } catch {
      logAndSend(400, { message: 'Invalid JSON body' });
      return;
    }
    if (!body || typeof body !== 'object') {
      logAndSend(400, { message: 'JSON body required' });
      return;
    }
    const id = nextId(col);
    const errors = validators[col](body, null);
    if (Object.keys(errors).length > 0) {
      logAndSend(422, { message: 'Validation failed', errors });
      return;
    }
    const item = factories[col](body, id);
    store[col].push(item);
    logAndSend(201, item);
    return;
  }

  if (subParts.length >= 1) {
    const id = Number.parseInt(subParts[0], 10);
    if (Number.isNaN(id)) {
      logAndSend(400, { message: 'Invalid id' });
      return;
    }

    if (method === 'POST' && subParts[1] === 'restore') {
      const item = store[col].find((it) => it.id === id);
      if (!item) {
        logAndSend(404, { message: 'Not found' });
        return;
      }
      item.deletedAt = null;
      logAndSend(200, item);
      return;
    }

    const includeDeleted = isTruthyParam(sp.get('includeDeleted'));

    if (method === 'GET' && subParts.length === 1) {
      const item = findById(col, id, includeDeleted);
      if (!item) {
        logAndSend(404, { message: 'Not found' });
        return;
      }
      logAndSend(200, item);
      return;
    }

    if (method === 'PUT' && subParts.length === 1) {
      const idx = store[col].findIndex((it) => it.id === id);
      if (idx === -1) {
        logAndSend(404, { message: 'Not found' });
        return;
      }
      let body;
      try {
        body = await readBody(req);
      } catch {
        logAndSend(400, { message: 'Invalid JSON body' });
        return;
      }
      if (!body || typeof body !== 'object') {
        logAndSend(400, { message: 'JSON body required' });
        return;
      }
      const merged = mergeUpdate(store[col][idx], body);
      const errors = validators[col](merged, id);
      if (Object.keys(errors).length > 0) {
        logAndSend(422, { message: 'Validation failed', errors });
        return;
      }
      store[col][idx] = merged;
      logAndSend(200, merged);
      return;
    }

    if (method === 'DELETE' && subParts.length === 1) {
      const hard = isTruthyParam(sp.get('hard'));
      const idx = store[col].findIndex((it) => it.id === id);
      if (idx === -1) {
        logAndSend(404, { message: 'Not found' });
        return;
      }
      if (col === 'publishers') {
        const count = gamesCountForPublisher(id);
        if (count > 0) {
          logAndSend(409, { message: `У издательства есть связанные игры (${count})` });
          return;
        }
      }
      if (hard) {
        store[col].splice(idx, 1);
        logAndSend(204, '');
        return;
      }
      store[col][idx].deletedAt = new Date().toISOString();
      logAndSend(200, store[col][idx]);
      return;
    }
  }

  logAndSend(404, { message: 'Not found' });
}

function startServer() {
  const config = parseArgs();
  const server = http.createServer((req, res) => {
    handleRequest(req, res, config).catch((err) => {
      console.error(err);
      send(
        res,
        500,
        { message: 'Internal server error' },
        resolveCorsOrigin(req, config.origins),
      );
    });
  });
  server.listen(config.port, config.host, () => {
    console.log(
      `Board games mock API on http://${config.host}:${config.port} (CORS: ${config.origins.join(', ')}, access TTL: ${config.ttl}s)`,
    );
  });
}

startServer();