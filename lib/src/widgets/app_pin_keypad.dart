// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_icon.dart';
import 'package:glfuikit/src/widgets/app_ink_well.dart';
import 'package:glfuikit/src/widgets/app_text.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' show LucideIcons;

/// Цифровая клавиатура PIN: клавиши 0–9 и стирание.
///
/// Каждая клавиша — отдельная семантическая кнопка с подписью цифры (для
/// стирания — [backspaceLabel]); визуальный текст/иконка исключены из
/// семантики (`ExcludeSemantics`). Размер клавиши
/// [AppSpacing.pinKeySize] ≥ 48dp, зазор между клавишами —
/// [AppSpacing.xs]. При `enabled: false` обратные вызовы не вызываются, а
/// клавиши остаются видимыми и доступными как disabled.
///
/// Экраны: AppLock (ввод PIN, подтверждение, управление PIN).
class AppPinKeypad extends StatelessWidget {
  /// Создаёт клавиатуру с обработчиками [onDigit] и [onBackspace].
  const AppPinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.backspaceLabel,
    this.enabled = true,
  });

  /// Вызывается с цифрой `'0'..'9'` при нажатии клавиши.
  final ValueChanged<String> onDigit;

  /// Вызывается при нажатии клавиши стирания.
  final VoidCallback onBackspace;

  /// Готовая доступная подпись клавиши стирания от потребителя (l10n).
  final String backspaceLabel;

  /// Разрешает нажатия; при `false` callback не вызываются.
  final bool enabled;

  Color _foregroundColor(BuildContext context) {
    final scheme = AppTheme.of(context).colorScheme;
    return enabled
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: 0.38);
  }

  Widget _key({
    required String semanticLabel,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return AppInkWell(
      onTap: enabled ? onTap : null,
      enabled: enabled,
      semanticLabel: semanticLabel,
      borderRadius: BorderRadius.circular(AppSpacing.pinKeySize / 2),
      child: ExcludeSemantics(
        child: SizedBox(
          width: AppSpacing.pinKeySize,
          height: AppSpacing.pinKeySize,
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _digitKey(BuildContext context, String digit) {
    final textStyle = AppTheme.of(context).textTheme.headlineSmall
        .copyWith(color: _foregroundColor(context));
    return _key(
      semanticLabel: digit,
      onTap: () => onDigit(digit),
      child: AppText(digit, style: textStyle),
    );
  }

  Widget _backspaceKey(BuildContext context) {
    return _key(
      semanticLabel: backspaceLabel,
      onTap: onBackspace,
      child: AppIcon(
        LucideIcons.delete,
        size: AppSpacing.lg,
        color: _foregroundColor(context),
      ),
    );
  }

  Widget _row(BuildContext context, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            children[i],
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _row(context, <Widget>[
            _digitKey(context, '1'),
            _digitKey(context, '2'),
            _digitKey(context, '3'),
          ]),
          _row(context, <Widget>[
            _digitKey(context, '4'),
            _digitKey(context, '5'),
            _digitKey(context, '6'),
          ]),
          _row(context, <Widget>[
            _digitKey(context, '7'),
            _digitKey(context, '8'),
            _digitKey(context, '9'),
          ]),
          _row(context, <Widget>[
            const SizedBox(
              width: AppSpacing.pinKeySize,
              height: AppSpacing.pinKeySize,
            ),
            _digitKey(context, '0'),
            _backspaceKey(context),
          ]),
        ],
      ),
    );
  }
}
