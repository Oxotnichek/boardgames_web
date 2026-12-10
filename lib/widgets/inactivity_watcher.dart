import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/auth_notifier.dart';

typedef InactivityCallback = void Function();

class InactivityWatcher extends StatefulWidget {
  final Widget child;
  final AuthNotifier auth;
  final Duration inactivityTimeout;
  final Duration warnBefore;
  final VoidCallback onTimeout;
  final InactivityCallback onWarn;
  final Duration maxSessionDuration;

  const InactivityWatcher({
    super.key,
    required this.child,
    required this.auth,
    required this.onTimeout,
    required this.onWarn,
    this.inactivityTimeout = const Duration(minutes: 3),
    this.warnBefore = const Duration(seconds: 30),
    this.maxSessionDuration = const Duration(hours: 8),
  });

  @override
  State<InactivityWatcher> createState() => _InactivityWatcherState();
}

class _InactivityWatcherState extends State<InactivityWatcher> {
  Timer? _tick;
  DateTime _lastActivity = DateTime.now();
  bool _warned = false;

  @override
  void initState() {
    super.initState();
    _restoreActivityFromPrefs();
    _checkMaxSessionOnStart();
    HardwareKeyboard.instance.addHandler(_onKey);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _restoreActivityFromPrefs() {
    final last = widget.auth.lastActivityAt;
    if (last != null) {
      _lastActivity = last.toLocal();
    }
  }

  void _checkMaxSessionOnStart() {
    final loginAt = widget.auth.loginAt;
    if (loginAt == null) return;
    final elapsed = DateTime.now().difference(loginAt.toLocal());
    if (elapsed >= widget.maxSessionDuration) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onTimeout();
      });
    }
  }

  bool _onKey(KeyEvent event) {
    _registerActivity();
    return false;
  }

  void _onTick() {
    final loginAt = widget.auth.loginAt;
    if (loginAt != null) {
      final sessionElapsed = DateTime.now().difference(loginAt.toLocal());
      if (sessionElapsed >= widget.maxSessionDuration) {
        widget.onTimeout();
        return;
      }
    }

    final idle = DateTime.now().difference(_lastActivity);
    final warnAt = widget.inactivityTimeout - widget.warnBefore;
    if (!_warned && idle >= warnAt && idle < widget.inactivityTimeout) {
      _warned = true;
      widget.onWarn();
    }
    if (idle >= widget.inactivityTimeout) {
      widget.onTimeout();
    }
  }

  void _registerActivity() {
    _lastActivity = DateTime.now();
    _warned = false;
    unawaited(widget.auth.touchActivity());
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _registerActivity(),
      onPointerMove: (_) => _registerActivity(),
      onPointerSignal: (_) => _registerActivity(),
      child: widget.child,
    );
  }
}

Future<void> showInactivityWarningDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Сессия скоро завершится'),
      content: const Text(
        'Нет активности более 2,5 минут. Через 30 секунд вы будете '
        'автоматически разлогинены.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Продолжить работу'),
        ),
      ],
    ),
  );
}
