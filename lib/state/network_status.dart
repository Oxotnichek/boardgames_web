import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config.dart';

/// Отслеживание доступности API (offline / online) без перезагрузки страницы.
class NetworkStatus extends ChangeNotifier {
  NetworkStatus({Dio? probeDio}) : _probe = probeDio ?? Dio();

  final Dio _probe;
  bool _online = true;
  Timer? _retryTimer;
  VoidCallback? onBecameOnline;

  bool get isOnline => _online;

  void markOffline() {
    if (!_online) return;
    _online = false;
    notifyListeners();
    _scheduleRetry();
  }

  void markOnline() {
    if (_online) return;
    _online = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    notifyListeners();
    onBecameOnline?.call();
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      unawaited(checkNow());
    });
  }

  Future<bool> checkNow() async {
    final healthUrl = apiBaseUrl.replaceAll(
      RegExp(r'/api/?$'),
      '/api/__health',
    );
    try {
      await _probe.get<dynamic>(
        healthUrl,
        options: Options(
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
          validateStatus: (_) => true,
        ),
      );
      markOnline();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Network] still offline: $e');
      }
      markOffline();
      return false;
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }
}

/// Баннер «нет связи» поверх приложения.
class OfflineBanner extends StatelessWidget {
  final NetworkStatus status;
  final Widget child;

  const OfflineBanner({super.key, required this.status, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: status,
      builder: (context, _) {
        return Column(
          children: [
            if (!status.isOnline)
              Material(
                color: Theme.of(context).colorScheme.errorContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.cloud_off,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Нет соединения с сервером. '
                            'Данные недоступны — проверьте сеть.',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => status.checkNow(),
                          child: const Text('Повторить'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}
