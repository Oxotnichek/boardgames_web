import 'package:material_ui/material_ui.dart';

import '../core/api_exceptions.dart';
import '../core/api_messages.dart';

Future<void> runWithApiFeedback(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } on ForbiddenException catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(apiLoadErrorMessage(e))),
    );
  } on UnauthorizedException catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(apiLoadErrorMessage(e))),
    );
  }
}