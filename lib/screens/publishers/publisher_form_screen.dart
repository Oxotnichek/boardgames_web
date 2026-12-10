import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exceptions.dart';
import '../../models/publisher.dart';
import '../../repositories/publisher_repository.dart';
import '../../state/publisher_list_notifier.dart';
import '../../validation/validators.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/form_api_errors.dart';
import '../../widgets/unsaved_changes_scope.dart';

class PublisherFormScreen extends StatefulWidget {
  final int? publisherId;

  const PublisherFormScreen({super.key, this.publisherId});

  @override
  State<PublisherFormScreen> createState() => _PublisherFormScreenState();
}

class _PublisherFormScreenState extends State<PublisherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _countryController = TextEditingController();
  final _foundedYearController = TextEditingController();
  final _cityController = TextEditingController();
  final _websiteController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverFieldErrors = {};
  Publisher? _existing;

  bool get _isEdit => widget.publisherId != null;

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
    final publisher =
        await context.read<PublisherRepository>().findById(widget.publisherId!);
    if (!mounted) return;
    if (publisher == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Издательство не найдено')),
      );
      context.go('/publishers');
      return;
    }
    _existing = publisher;
    _nameController.text = publisher.name;
    _countryController.text = publisher.country;
    _foundedYearController.text = '${publisher.foundedYear}';
    _cityController.text = publisher.city;
    _websiteController.text = publisher.website;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _countryController.dispose();
    _foundedYearController.dispose();
    _cityController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = context.read<PublisherRepository>();
    final listNotifier = context.read<PublisherListNotifier>();
    setState(() {
      _serverFieldErrors = {};
      _saving = true;
    });
    try {
      final foundedYear = int.parse(_foundedYearController.text.trim());
      final draft = Publisher(
        id: _existing?.id ?? 0,
        name: _nameController.text.trim(),
        country: _countryController.text.trim(),
        foundedYear: foundedYear,
        city: _cityController.text.trim(),
        website: _websiteController.text.trim(),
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
      context.go('/publishers');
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
        title: _isEdit ? 'Редактирование издательства' : 'Новое издательство',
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
                      (x) => maxLength(x, 160, fieldName: 'Название'),
                    ],
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _countryController,
              decoration: const InputDecoration(
                labelText: 'Страна',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(
                v,
                [
                  (x) => requiredText(x, fieldName: 'Страна'),
                  (x) => maxLength(x, 80, fieldName: 'Страна'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _foundedYearController,
              decoration: const InputDecoration(
                labelText: 'Год основания',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(
                v,
                [
                  (x) => requiredText(x, fieldName: 'Год основания'),
                  (x) => yearInRange(x, fieldName: 'Год основания'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'Город',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(
                v,
                [
                  (x) => requiredText(x, fieldName: 'Город'),
                  (x) => maxLength(x, 80, fieldName: 'Город'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _websiteController,
              decoration: const InputDecoration(
                labelText: 'Сайт',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
              onChanged: (_) => _markDirty(),
              validator: (v) => maxLength(v, 200, fieldName: 'Сайт'),
            ),
          ],
        ),
      ),
    );
  }
}