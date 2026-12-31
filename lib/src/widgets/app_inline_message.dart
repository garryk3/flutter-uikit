// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:glfuikit/src/theme/app_semantic_colors.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_button.dart';
import 'package:glfuikit/src/widgets/app_icon.dart';
import 'package:glfuikit/src/widgets/app_text.dart';

/// Компактная inline-строка статуса/ошибки/подсказки без контейнера-плашки.
///
/// Тон задаётся [AppStatusTone]: цвет текста и иконки берётся из
/// [resolveStatusToneColor]. Если [icon] не передан, для [AppStatusTone.error]
/// и [AppStatusTone.warning] показывается ведущая иконка по умолчанию, чтобы
/// смысл не передавался только цветом; для остальных тонов иконки нет.
/// Опциональное текстовое действие ([actionLabel]/[onAction]) — `AppButton`
/// text с touch target ≥48dp. Для динамических статусов включите [liveRegion].
///
/// Не заменяет [AppWarningBanner] (плашка с рамкой/фоном) и [AppErrorState]
/// (полноценное состояние с retry): это строка внутри формы или секции.
///
/// Экраны: Настройки (статус backup/проверки обновлений), онбординг
/// (ошибка сохранения), формы целей (inline-ошибка активов).
class AppInlineMessage extends StatelessWidget {
  /// Создаёт inline-сообщение; [actionLabel] и [onAction] задаются парой.
  const AppInlineMessage({
    super.key,
    required this.message,
    this.tone = AppStatusTone.neutral,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.liveRegion = false,
    this.semanticLabel,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'actionLabel и onAction задаются вместе',
       );

  /// Текст сообщения; переносится, не обрезается.
  final String message;

  /// Семантический тон сообщения; определяет цвет текста и иконку по умолчанию.
  final AppStatusTone tone;

  /// Ведущая иконка; `null` — иконка по умолчанию для тона (только у
  /// `error`/`warning`) или отсутствие иконки у остальных тонов.
  final IconData? icon;

  /// Подпись опционального текстового действия (например, «Повторить»).
  final String? actionLabel;

  /// Обработчик действия; задаётся вместе с [actionLabel].
  final VoidCallback? onAction;

  /// Помечает сообщение как live-region для озвучивания динамических статусов.
  final bool liveRegion;

  /// Ярлык для screen reader; `null` — читается [message].
  final String? semanticLabel;

  IconData? get _resolvedIcon =>
      icon ??
      switch (tone) {
        AppStatusTone.error => LucideIcons.circleAlert,
        AppStatusTone.warning => LucideIcons.triangleAlert,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final color = resolveStatusToneColor(context, tone);
    final resolvedIcon = _resolvedIcon;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (resolvedIcon != null) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: AppIcon(resolvedIcon, size: 18, color: color),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        Expanded(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Semantics(
                container: true,
                liveRegion: liveRegion,
                label: semanticLabel ?? message,
                excludeSemantics: true,
                child: AppText(
                  message,
                  style: theme.textTheme.bodySmall.copyWith(color: color),
                ),
              ),
              if (actionLabel != null)
                AppButton(
                  label: actionLabel!,
                  variant: AppButtonVariant.text,
                  onPressed: onAction,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
