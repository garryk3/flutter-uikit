// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_shadcn_theme.dart';

/// Тонкий разделитель (1dp) цвета границы темы.
///
/// Экраны: Аудит (хронология ревизий), детали операций/активов, списки
/// Настроек и Ещё.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent = 0, this.endIndent = 0});

  final double indent, endIndent;

  @override
  Widget build(BuildContext context) {
    return AppShadcnLocalTheme(
      child: Divider(
        indent: indent,
        endIndent: endIndent,
        theme: const DividerTheme(height: 1),
      ),
    );
  }
}
