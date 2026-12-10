import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exceptions.dart';
import '../../models/genre.dart';
import '../../repositories/genre_repository.dart';
import '../../state/genre_list_notifier.dart';
import '../../validation/validators.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/form_api_errors.dart';
import '../../widgets/unsaved_changes_scope.dart';

class GenreFormScreen extends StatefulWidget {
  final int? genreId;

  const GenreFormScreen({super.key, this.genreId});

  @override
  State<GenreFormScreen> createState() => _GenreFormScreenState();
}

class _GenreFormScreenState extends State<GenreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverFieldErrors = {};
  Genre? _existing;

  bool get _isEdit => widget.genreId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_isEdit) {
      setState(() => _loading = false);
      return;
    }
    final genre =
        await context.read<GenreRepository>().findById(widget.genreId!);
    if (!mounted) return;
    if (genre == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Жанр не найден')),
      );
      context.go('/genres');
      return;
    }
    _existing = genre;
    _nameController.text = genre.name;
    _descriptionController.text = genre.description;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = context.read<GenreRepository>();
    final listNotifier = context.read<GenreListNotifier>();
    setState(() {
      _serverFieldErrors = {};
      _saving = true;
    });
    try {
      final draft = Genre(
        id: _existing?.id ?? 0,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        deletedAt: _existing?.deletedAt,
      );
      if (_isEdit) {
        await repo.update(draft);
      } else {
        await repo.create(draft);
      }
      await listNotifier.load();
      if (!mounted) return;
      setState(() {
        _dirty = false;
        _saving = false;
      });
      context.go('/genres');
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverFieldErrors = e.errors;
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
    return UnsavedChangesScope(
      dirty: _dirty,
      child: EntityFormScaffold(
        title: _isEdit ? 'Редактирование жанра' : 'Новый жанр',
        formKey: _formKey,
        onSave: _save,
        loading: _loading,
        saving: _saving,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Название',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _markDirty(),
              validator: (v) =>
                  mergeFieldError('name', _serverFieldErrors) ??
                  chainValidators(
                    v,
                    [
                      (x) => requiredText(x, fieldName: 'Название'),
                      (x) => maxLength(x, 120, fieldName: 'Название'),
                    ],
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Описание',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              onChanged: (_) => _markDirty(),
              validator: (v) => maxLength(v, 2000, fieldName: 'Описание'),
            ),
          ],
        ),
      ),
    );
  }
}