// ignore_for_file: type=lint
// glfuikit: единственное место, где разрешены сырые виджеты дизайн-системы
// (см. doc/README.md).
import 'package:flutter/widgets.dart';
import 'package:glfuikit/src/theme/app_spacing.dart';
import 'package:glfuikit/src/theme/app_theme.dart';
import 'package:glfuikit/src/widgets/app_divider.dart';
import 'package:glfuikit/src/widgets/app_text.dart';

/// Одна ревизия для [AppRevisionList]: заголовок, необязательный подзаголовок
/// и строки diff.
class AppRevisionItem {
  /// Создаёт элемент ревизии; [lines] — готовые строки diff от потребителя.
  const AppRevisionItem({
    required this.title,
    this.subtitle,
    this.lines = const <String>[],
  });

  /// Заголовок ревизии (например, номер и действие), стиль `titleSmall`.
  final String title;

  /// Подзаголовок (например, дата/автор), стиль `bodySmall` цветом
  /// `onSurfaceVariant`.
  final String? subtitle;

  /// Готовые строки diff, стиль `bodySmall`.
  final List<String> lines;
}

/// Append-only список ревизий с заголовками, подзаголовками и строками diff.
///
/// Элементы идут сверху вниз, разделители [AppDivider] стоят только между
/// соседними элементами (после последнего не рисуются), вертикальный отступ
/// элемента — [AppSpacing.sm]. Каждый элемент объединён в один семантический
/// узел (`MergeSemantics`), поэтому заголовок, подзаголовок и строки читаются
/// по порядку без дублирования. Пустой [items] показывает [emptyText] (если
/// задан) или `SizedBox.shrink()`; доменная логика diff, форматирование даты и
/// денег остаются у потребителя.
///
/// Экраны: детали операций/доходов-расходов (аудит ревизий).
class AppRevisionList extends StatelessWidget {
  /// Создаёт список ревизий; пустой [items] рендерит [emptyText] или ничего.
  const AppRevisionList({super.key, required this.items, this.emptyText});

  /// Ревизии в порядке отображения (обычно новые сверху).
  final List<AppRevisionItem> items;

  /// Текст пустого состояния; при `null` пустой список ничего не рендерит.
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    if (items.isEmpty) {
      final text = emptyText;
      if (text == null) return const SizedBox.shrink();
      return AppText(
        text,
        style: theme.textTheme.bodySmall.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    final bodySmall = theme.textTheme.bodySmall;
    final linesStyle = bodySmall.copyWith(
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final mutedStyle = bodySmall.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const AppDivider(),
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppText(items[i].title, style: theme.textTheme.titleSmall),
                  if (items[i].subtitle != null)
                    AppText(items[i].subtitle!, style: mutedStyle),
                  for (final line in items[i].lines)
                    AppText(line, style: linesStyle),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
