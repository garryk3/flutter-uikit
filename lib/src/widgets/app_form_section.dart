// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';
import 'package:flutter_uikit/src/theme/app_spacing.dart';
import 'package:flutter_uikit/src/widgets/app_text.dart';

/// Секция формы: заголовок (titleMedium), опциональный subtitle, общая
/// ошибка секции и поля с компактным ритмом 12dp. Errors не сдвигают label
/// за пределы viewport (inputs.md §4).
///
/// Экраны: все формы — AccountForm, InvestmentForm, PropertyForm,
/// TransactionForm, TransferForm, CashflowForm, ValuationForm, GoalForm,
/// CategoryForm, CurrencyForm.
class AppFormSection extends StatelessWidget {
  const AppFormSection({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.errorText,
  });

  final String title;
  final String? subtitle, errorText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTheme.of(context).textTheme;
    final scheme = AppTheme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppText(title, style: textTheme.titleMedium),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xxs),
          AppText(
            subtitle!,
            style: textTheme.bodySmall.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        if (errorText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xxs),
          AppText(
            errorText!,
            style: textTheme.bodySmall.copyWith(color: scheme.error),
          ),
        ],
        SizedBox(height: children.isEmpty ? 0 : AppSpacing.sm),
        for (var i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          children[i],
        ],
      ],
    );
  }
}
