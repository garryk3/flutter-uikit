// ignore_for_file: type=lint
// flutter_uikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:flutter_uikit/src/theme/app_shadcn_theme.dart';
import 'package:flutter_uikit/src/theme/app_spacing.dart';
import 'package:flutter_uikit/src/theme/app_theme.dart';
import 'package:flutter_uikit/src/widgets/app_text.dart';

/// Прогресс: `value == null` — неопределённый; иначе clamp 0..1.
/// [label] видимая подпись, [semanticLabel] — доступное описание состояния.
///
/// Экраны: Цели (progress bar цели), GoalDetails (прогресс/дефицит),
/// Настройки (прогресс импорта/экспорта).
class AppProgress extends StatelessWidget {
  const AppProgress({
    super.key,
    required this.value,
    this.label,
    this.semanticLabel,
    this.semanticsValue,
  });

  final double? value; // null = indeterminate, иначе clamp 0..1
  final String? label;
  final String? semanticLabel;

  /// Доступное значение (например, «50%»): без него TalkBack не сообщает,
  /// насколько заполнен индикатор.
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final clamped = value == null ? null : value!.clamp(0.0, 1.0);
    final indicator = AppShadcnLocalTheme(
      child: Semantics(
        label: semanticLabel ?? label,
        value: semanticsValue,
        child: LinearProgressIndicator(value: clamped),
      ),
    );
    if (label == null) return indicator;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        indicator,
        const SizedBox(height: AppSpacing.xs),
        AppText(label!, style: AppTheme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
