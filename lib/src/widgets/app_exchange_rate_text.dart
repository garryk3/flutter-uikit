// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/l10n/uikit_strings.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/widgets/app_text.dart';

/// Строка курса: значение, источник и дата. Ручной курс ([manual]) помечается
/// иконкой карандаша, а в Semantics — подписью [manualLabel] (по умолчанию
/// `UIKitStrings.manualRate`, русское «Вручную»). Недоступный курс View
/// отображает текстом «Курс недоступен», не нулём (finance.md §4).
///
/// Экраны: TransactionDetails, CashflowDetails (курс операции),
/// ValuationForm (ручной курс), CurrencyForm, курсовая секция Настроек.
class AppExchangeRateText extends StatelessWidget {
  const AppExchangeRateText({
    super.key,
    required this.formattedRate,
    required this.sourceLabel,
    required this.dateText,
    this.manual = false,
    this.manualLabel,
  });

  final String formattedRate, sourceLabel, dateText;
  final bool manual;

  /// Семантическая пометка ручного курса; null — `UIKitStrings.manualRate`.
  final String? manualLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    final String? manualText = manual
        ? (manualLabel ?? UIKitStrings.of(context).manualRate)
        : null;
    final String semanticsLabel = <String>[
      formattedRate,
      sourceLabel,
      dateText,
      if (manualText != null) manualText,
    ].join(', ');
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (manual) ...<Widget>[
              Icon(
                LucideIcons.pencil,
                size: 14,
                color: scheme.onSurfaceVariant,
                semanticLabel: null,
              ),
              const SizedBox(width: AppSpacing.xxs),
            ],
            Flexible(
              child: AppText(
                '$formattedRate · $sourceLabel · $dateText',
                style: textTheme.bodySmall.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
