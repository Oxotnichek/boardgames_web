const http = require('http');
const fs = require('fs');
const path = require('path');
const root = __dirname;
http
  .createServer((req, res) => {
    const urlPath = decodeURIComponent((req.url || '/').split('?')[0]);
    const file = path.join(root, urlPath === '/' ? 'network_mock.html' : urlPath);
    if (!file.startsWith(root) || !fs.existsSync(file)) {
      res.writeHead(404);
      res.end('not found');
      return;
    }
    const ext = path.extname(file);
    const type =
      ext === '.html'
        ? 'text/html; charset=utf-8'
        : ext === '.png'
          ? 'image/png'
          : 'text/plain';
    res.writeHead(200, { 'Content-Type': type });
    fs.createReadStream(file).pipe(res);
  })
  .listen(8765, '127.0.0.1', () => console.log('ok 8765'));
