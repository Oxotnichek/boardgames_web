import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exceptions.dart';
import '../../models/designer.dart';
import '../../repositories/designer_repository.dart';
import '../../state/designer_list_notifier.dart';
import '../../validation/validators.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/form_api_errors.dart';
import '../../widgets/unsaved_changes_scope.dart';

class DesignerFormScreen extends StatefulWidget {
  final int? designerId;

  const DesignerFormScreen({super.key, this.designerId});

  @override
  State<DesignerFormScreen> createState() => _DesignerFormScreenState();
}

class _DesignerFormScreenState extends State<DesignerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _countryController = TextEditingController();
  final _emailController = TextEditingController();
  final _bioController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  String? _emailDuplicateError;
  Map<String, String> _serverFieldErrors = {};
  Designer? _existing;

  bool get _isEdit => widget.designerId != null;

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
    final designer =
        await context.read<DesignerRepository>().findById(widget.designerId!);
    if (!mounted) return;
    if (designer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Дизайнер не найден')),
      );
      context.go('/designers');
      return;
    }
    _existing = designer;
    _firstNameController.text = designer.firstName;
    _lastNameController.text = designer.lastName;
    _countryController.text = designer.country;
    _emailController.text = designer.email;
    _bioController.text = designer.bio;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _countryController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = context.read<DesignerRepository>();
    final listNotifier = context.read<DesignerListNotifier>();
    setState(() {
      _serverFieldErrors = {};
      _emailDuplicateError = null;
      _saving = true;
    });
    try {
      final draft = Designer(
        id: _existing?.id ?? 0,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        country: _countryController.text.trim(),
        email: _emailController.text.trim(),
        bio: _bioController.text.trim(),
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
      context.go('/designers');
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverFieldErrors = e.errors;
        _emailDuplicateError = e.errors['email'];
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

  String? _emailValidator(String? value) {
    final formatError = emailFormat(value);
    if (formatError != null) return formatError;
    return _emailDuplicateError ?? mergeFieldError('email', _serverFieldErrors);
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesScope(
      dirty: _dirty,
      child: EntityFormScaffold(
        title: _isEdit ? 'Редактирование дизайнера' : 'Новый дизайнер',
        formKey: _formKey,
        onSave: _save,
        loading: _loading,
        saving: _saving,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'Имя',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(
                v,
                [
                  (x) => requiredText(x, fieldName: 'Имя'),
                  (x) => maxLength(x, 80, fieldName: 'Имя'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lastNameController,
              decoration: const InputDecoration(
                labelText: 'Фамилия',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => _markDirty(),
              validator: (v) => chainValidators(
                v,
                [
                  (x) => requiredText(x, fieldName: 'Фамилия'),
                  (x) => maxLength(x, 80, fieldName: 'Фамилия'),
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
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) {
                if (_emailDuplicateError != null) {
                  setState(() => _emailDuplicateError = null);
                }
                _markDirty();
              },
              validator: _emailValidator,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bioController,
              decoration: const InputDecoration(
                labelText: 'Биография',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
              onChanged: (_) => _markDirty(),
              validator: (v) => maxLength(v, 4000, fieldName: 'Биография'),
            ),
          ],
        ),
      ),
    );
  }
}