import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api_exceptions.dart';
import '../../models/club_member.dart';
import '../../models/membership_card.dart';
import '../../repositories/club_member_repository.dart';
import '../../state/club_member_list_notifier.dart';
import '../../validation/validators.dart';
import '../../widgets/entity_form_scaffold.dart';
import '../../widgets/form_api_errors.dart';
import '../../widgets/unsaved_changes_scope.dart';

class MemberFormScreen extends StatefulWidget {
  final int? memberId;

  const MemberFormScreen({super.key, this.memberId});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cardNumberController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  String? _emailDuplicateError;
  Map<String, String> _serverFieldErrors = {};
  ClubMember? _existing;
  DateTime _issuedAt = DateTime.now();
  DateTime _expiresAt = DateTime.now().add(const Duration(days: 365));
  String _cardStatus = 'active';

  static const _statusOptions = {
    'active': 'Активна',
    'expired': 'Истекла',
    'blocked': 'Заблокирована',
  };

  bool get _isEdit => widget.memberId != null;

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
    final member =
        await context.read<ClubMemberRepository>().findById(widget.memberId!);
    if (!mounted) return;
    if (member == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Участник не найден')),
      );
      context.go('/members');
      return;
    }
    _existing = member;
    _firstNameController.text = member.firstName;
    _lastNameController.text = member.lastName;
    _emailController.text = member.email;
    _phoneController.text = member.phone;
    _cardNumberController.text = member.card.number;
    _issuedAt = member.card.issuedAt;
    _expiresAt = member.card.expiresAt;
    _cardStatus = member.card.status;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d.$m.${date.year}';
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onPicked(picked);
      _markDirty();
      setState(() {});
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_expiresAt.isBefore(_issuedAt)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Дата окончания карты не может быть раньше даты выдачи'),
        ),
      );
      return;
    }
    final repo = context.read<ClubMemberRepository>();
    final listNotifier = context.read<ClubMemberListNotifier>();
    final email = _emailController.text.trim();
    setState(() {
      _serverFieldErrors = {};
      _emailDuplicateError = null;
      _saving = true;
    });
    try {
      final card = MembershipCard(
        number: _cardNumberController.text.trim(),
        issuedAt: _issuedAt,
        expiresAt: _expiresAt,
        status: _cardStatus,
      );
      final draft = ClubMember(
        id: _existing?.id ?? 0,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: email,
        phone: _phoneController.text.trim(),
        card: card,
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
      context.go('/members');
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

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesScope(
      dirty: _dirty,
      child: EntityFormScaffold(
        title: _isEdit ? 'Редактирование участника' : 'Новый участник',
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
              validator: (v) {
                final base = emailFormat(v);
                if (base != null) return base;
                return _emailDuplicateError ??
                    mergeFieldError('email', _serverFieldErrors);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Телефон',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              onChanged: (_) => _markDirty(),
              validator: (v) => phoneFormat(v),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Членский билет',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cardNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Номер карты',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => _markDirty(),
                      validator: (v) => chainValidators(
                        v,
                        [
                          (x) => requiredText(x, fieldName: 'Номер карты'),
                          (x) => maxLength(x, 32, fieldName: 'Номер карты'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Дата выдачи'),
                      subtitle: Text(_formatDate(_issuedAt)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () => _pickDate(
                        initial: _issuedAt,
                        onPicked: (d) => _issuedAt = d,
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Действует до'),
                      subtitle: Text(_formatDate(_expiresAt)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () => _pickDate(
                        initial: _expiresAt,
                        onPicked: (d) => _expiresAt = d,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value: _cardStatus,
                      decoration: const InputDecoration(
                        labelText: 'Статус',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final entry in _statusOptions.entries)
                          DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _cardStatus = value);
                        _markDirty();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}