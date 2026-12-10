import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exceptions.dart';
import '../../models/board_game.dart';
import '../../models/designer.dart';
import '../../models/genre.dart';
import '../../models/publisher.dart';
import '../../repositories/board_game_repository.dart';
import '../../repositories/designer_repository.dart';
import '../../repositories/genre_repository.dart';
import '../../repositories/publisher_repository.dart';
import '../../state/board_game_list_notifier.dart';
import '../../validation/validators.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/multi_id_chips_field.dart';
import '../../widgets/form_api_errors.dart';
import '../../widgets/unsaved_changes_scope.dart';

class GameFormScreen extends StatefulWidget {
  final int? gameId;

  const GameFormScreen({super.key, this.gameId});

  @override
  State<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends State<GameFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _skuController = TextEditingController();
  final _yearController = TextEditingController();
  final _minPlayersController = TextEditingController();
  final _maxPlayersController = TextEditingController();
  final _playTimeController = TextEditingController();
  final _ageFromController = TextEditingController();
  final _complexityController = TextEditingController();
  final _stockTotalController = TextEditingController();
  final _stockAvailableController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  String? _skuDuplicateError;
  Map<String, String> _serverFieldErrors = {};
  BoardGame? _existing;

  List<Publisher> _publishers = [];
  List<Genre> _genres = [];
  List<Designer> _allDesigners = [];
  List<Designer> _designerOptions = [];
  List<BoardGame> _allGames = [];

  int? _publisherId;
  List<int> _genreIds = [];
  List<int> _designerIds = [];

  bool get _isEdit => widget.gameId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final gamesRepo = context.read<BoardGameRepository>();
    final publishersRepo = context.read<PublisherRepository>();
    final genresRepo = context.read<GenreRepository>();
    final designersRepo = context.read<DesignerRepository>();

    final results = await Future.wait([
      publishersRepo.findAll(),
      genresRepo.findAll(),
      designersRepo.findAll(),
      gamesRepo.findAll(includeDeleted: true),
      if (_isEdit) gamesRepo.findById(widget.gameId!) else Future.value(null),
    ]);

    if (!mounted) return;

    _publishers = results[0] as List<Publisher>;
    _genres = results[1] as List<Genre>;
    _allDesigners = results[2] as List<Designer>;
    _allGames = results[3] as List<BoardGame>;
    _existing = _isEdit ? results[4] as BoardGame? : null;

    if (_isEdit && _existing == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Игра не найдена')));
      context.go('/games');
      return;
    }

    if (_existing != null) {
      final game = _existing!;
      _titleController.text = game.title;
      _skuController.text = game.sku;
      _yearController.text = '${game.year}';
      _minPlayersController.text = '${game.minPlayers}';
      _maxPlayersController.text = '${game.maxPlayers}';
      _playTimeController.text = '${game.playTimeMinutes}';
      _ageFromController.text = '${game.ageFrom}';
      _complexityController.text = game.complexity.toStringAsFixed(1);
      _stockTotalController.text = '${game.stockTotal}';
      _stockAvailableController.text = '${game.stockAvailable}';
      _publisherId = game.publisherId;
      _genreIds = List<int>.from(game.genreIds);
      _designerIds = List<int>.from(game.designerIds);
    }

    _refreshDesignerOptions();
    setState(() => _loading = false);
  }

  void _refreshDesignerOptions() {
    if (_publisherId == null) {
      _designerOptions = List<Designer>.from(_allDesigners);
      return;
    }
    final ids = <int>{};
    for (final game in _allGames) {
      if (game.publisherId == _publisherId) {
        ids.addAll(game.designerIds);
      }
    }
    if (ids.isEmpty) {
      _designerOptions = List<Designer>.from(_allDesigners);
    } else {
      _designerOptions = _allDesigners
          .where((d) => ids.contains(d.id))
          .toList();
      _designerIds = _designerIds.where((id) => ids.contains(id)).toList();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _skuController.dispose();
    _yearController.dispose();
    _minPlayersController.dispose();
    _maxPlayersController.dispose();
    _playTimeController.dispose();
    _ageFromController.dispose();
    _complexityController.dispose();
    _stockTotalController.dispose();
    _stockAvailableController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  String? _playersRangeValidator(String? _) {
    final minErr = chainValidators(_minPlayersController.text, [
      (x) => requiredText(x, fieldName: 'Мин. игроков'),
      (x) => positiveInt(x, fieldName: 'Мин. игроков'),
      (x) => intInRange(x, 1, 20, fieldName: 'Мин. игроков'),
    ]);
    if (minErr != null) return minErr;
    final maxErr = chainValidators(_maxPlayersController.text, [
      (x) => requiredText(x, fieldName: 'Макс. игроков'),
      (x) => positiveInt(x, fieldName: 'Макс. игроков'),
      (x) => intInRange(x, 1, 20, fieldName: 'Макс. игроков'),
    ]);
    if (maxErr != null) return maxErr;
    final min = int.parse(_minPlayersController.text.trim());
    final max = int.parse(_maxPlayersController.text.trim());
    if (min > max) return 'Мин. игроков не может быть больше макс.';
    return null;
  }

  String? _stockValidator(String? _) {
    final totalErr = chainValidators(_stockTotalController.text, [
      (x) => requiredText(x, fieldName: 'Всего на складе'),
      (x) => intInRange(x, 0, 100000, fieldName: 'Всего на складе'),
    ]);
    if (totalErr != null) return totalErr;
    final availErr = chainValidators(_stockAvailableController.text, [
      (x) => requiredText(x, fieldName: 'Доступно'),
      (x) => intInRange(x, 0, 100000, fieldName: 'Доступно'),
    ]);
    if (availErr != null) return availErr;
    final total = int.parse(_stockTotalController.text.trim());
    final available = int.parse(_stockAvailableController.text.trim());
    if (available > total) {
      return 'Доступно не может превышать общий остаток';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final gamesRepo = context.read<BoardGameRepository>();
    final listNotifier = context.read<BoardGameListNotifier>();
    final sku = _skuController.text.trim();
    setState(() {
      _serverFieldErrors = {};
      _skuDuplicateError = null;
    });

    setState(() => _saving = true);
    try {
      final draft = BoardGame(
        id: _existing?.id ?? 0,
        title: _titleController.text.trim(),
        sku: sku,
        year: int.parse(_yearController.text.trim()),
        minPlayers: int.parse(_minPlayersController.text.trim()),
        maxPlayers: int.parse(_maxPlayersController.text.trim()),
        playTimeMinutes: int.parse(_playTimeController.text.trim()),
        ageFrom: int.parse(_ageFromController.text.trim()),
        complexity: double.parse(
          _complexityController.text.trim().replaceAll(',', '.'),
        ),
        publisherId: _publisherId!,
        genreIds: List<int>.from(_genreIds),
        designerIds: List<int>.from(_designerIds),
        stockTotal: int.parse(_stockTotalController.text.trim()),
        stockAvailable: int.parse(_stockAvailableController.text.trim()),
        deletedAt: _existing?.deletedAt,
      );
      if (_isEdit) {
        await gamesRepo.update(draft);
      } else {
        await gamesRepo.create(draft);
      }
      await listNotifier.load();
      if (!mounted) return;
      setState(() {
        _dirty = false;
        _saving = false;
      });
      context.go('/games');
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverFieldErrors = e.errors;
        _skuDuplicateError = e.errors['sku'];
      });
      _formKey.currentState!.validate();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showApiSaveError(context, e);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showApiSaveError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final genreOptions = _genres
        .map((g) => ChipOption(id: g.id, label: g.name))
        .toList(growable: false);
    final designerOptions = _designerOptions
        .map((d) => ChipOption(id: d.id, label: d.fullName))
        .toList(growable: false);

    return UnsavedChangesScope(
      dirty: _dirty,
      child: EntityFormScaffold(
        title: _isEdit ? 'Редактирование игры' : 'Новая игра',
        formKey: _formKey,
        onSave: _save,
        loading: _loading,
        saving: _saving,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Название',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _markDirty(),
              validator: (v) =>
                  mergeFieldError('title', _serverFieldErrors) ??
                  chainValidators(v, [
                    (x) => requiredText(x, fieldName: 'Название'),
                    (x) => maxLength(x, 200, fieldName: 'Название'),
                  ]),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _skuController,
              decoration: const InputDecoration(
                labelText: 'Артикул (SKU)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_skuDuplicateError != null ||
                    _serverFieldErrors.containsKey('sku')) {
                  setState(() {
                    _skuDuplicateError = null;
                    _serverFieldErrors = Map<String, String>.from(
                      _serverFieldErrors,
                    )..remove('sku');
                  });
                }
                _markDirty();
              },
              validator: (v) {
                final base = skuFormat(v);
                if (base != null) return base;
                return _skuDuplicateError;
              },
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(
                  labelText: 'Год выпуска',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (_) => _markDirty(),
                validator: (v) => chainValidators(v, [
                  (x) => requiredText(x, fieldName: 'Год'),
                  (x) => yearInRange(x, fieldName: 'Год'),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 160,
                  child: TextFormField(
                    controller: _minPlayersController,
                    decoration: const InputDecoration(
                      labelText: 'Мин. игроков',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _markDirty(),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: TextFormField(
                    controller: _maxPlayersController,
                    decoration: const InputDecoration(
                      labelText: 'Макс. игроков',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _markDirty(),
                  ),
                ),
              ],
            ),
            FormField<String>(
              validator: _playersRangeValidator,
              builder: (state) {
                if (state.hasError) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      state.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _playTimeController,
              decoration: const InputDecoration(
                labelText: 'Время партии (мин)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(v, [
                (x) => requiredText(x, fieldName: 'Время партии'),
                (x) => positiveInt(x, fieldName: 'Время партии'),
              ]),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ageFromController,
              decoration: const InputDecoration(
                labelText: 'Возраст от',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(v, [
                (x) => requiredText(x, fieldName: 'Возраст'),
                (x) => intInRange(x, 0, 18, fieldName: 'Возраст'),
              ]),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _complexityController,
              decoration: const InputDecoration(
                labelText: 'Сложность (1.0–5.0)',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(v, [
                (x) => requiredText(x, fieldName: 'Сложность'),
                (x) => positiveNumber(x, fieldName: 'Сложность'),
              ]),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _stockTotalController,
                    decoration: const InputDecoration(
                      labelText: 'Всего на складе',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _markDirty(),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: TextFormField(
                    controller: _stockAvailableController,
                    decoration: const InputDecoration(
                      labelText: 'Доступно',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _markDirty(),
                  ),
                ),
              ],
            ),
            FormField<String>(
              validator: _stockValidator,
              builder: (state) {
                if (state.hasError) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      state.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              // ignore: deprecated_member_use
              value: _publisherId,
              decoration: const InputDecoration(
                labelText: 'Издательство',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final publisher in _publishers)
                  DropdownMenuItem(
                    value: publisher.id,
                    child: Text(publisher.name),
                  ),
              ],
              onChanged: (value) {
                setState(() {
                  _publisherId = value;
                  _refreshDesignerOptions();
                });
                _markDirty();
              },
              validator: (value) =>
                  value == null ? 'Выберите издательство' : null,
            ),
            const SizedBox(height: 16),
            MultiIdChipsField(
              key: ValueKey('genres-${_genreIds.join(',')}'),
              label: 'Жанры',
              options: genreOptions,
              initialValue: _genreIds,
              onSelectionChanged: (ids) {
                _genreIds = ids;
                _markDirty();
              },
              validator: (ids) => (ids == null || ids.isEmpty)
                  ? 'Выберите хотя бы один жанр'
                  : null,
            ),
            const SizedBox(height: 16),
            MultiIdChipsField(
              key: ValueKey(
                'designers-$_publisherId-${_designerIds.join(',')}',
              ),
              label: 'Дизайнеры',
              options: designerOptions,
              initialValue: _designerIds,
              onSelectionChanged: (ids) {
                _designerIds = ids;
                _markDirty();
              },
            ),
          ],
        ),
      ),
    );
  }
}
