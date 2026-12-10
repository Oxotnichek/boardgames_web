import 'package:material_ui/material_ui.dart';

/// Breakpoints из ПР6 (ширины окна 360 / 768 / 1280 / 1920).
abstract final class Breakpoints {
  static const double compact = 768;
  static const double expanded = 1280;
  static const double contentMaxWidth = 1400;
}

enum AppLayoutSize { compact, medium, expanded }

AppLayoutSize layoutSizeOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < Breakpoints.compact) return AppLayoutSize.compact;
  if (width < Breakpoints.expanded) return AppLayoutSize.medium;
  return AppLayoutSize.expanded;
}

bool useBottomNavigation(BuildContext context) =>
    layoutSizeOf(context) == AppLayoutSize.compact;

bool useExtendedRail(BuildContext context) =>
    layoutSizeOf(context) == AppLayoutSize.expanded;

bool useTableLayout(BuildContext context) =>
    layoutSizeOf(context) == AppLayoutSize.expanded;

int cardGridColumns(BuildContext context) {
  switch (layoutSizeOf(context)) {
    case AppLayoutSize.compact:
      return 1;
    case AppLayoutSize.medium:
    case AppLayoutSize.expanded:
      return 2;
  }
}

/// Ограничивает ширину контента на очень широких экранах (≈1920).
Widget constrainPageContent(Widget child) {
  return Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: Breakpoints.contentMaxWidth),
      child: child,
    ),
  );
}
