// ignore_for_file: type=lint
// Зона дизайн-токенов: seed-цвет и прямые Color(...) разрешены только здесь.
import 'package:flutter/widgets.dart';
import 'package:flutter_uikit/src/theme/app_theme_tokens.dart';

/// Токены темы и точка чтения темы для компонентов.
abstract final class AppTheme {
  /// Сид-цвет по умолчанию; потребитель может передать свой в
  /// `AppShadcnTheme.light/dark(seedColor: ...)`.
  static const Color defaultSeedColor = Color(0xFF2E7D32);

  /// Единая точка чтения темы для кода компонентов.
  ///
  /// Источник — shadcn-тема из `ShadcnApp` ([AppThemeTokens]); имена
  /// ролей (`.colorScheme.*`, `.textTheme.*`) сохранены.
  static AppThemeTokens of(BuildContext context) => AppThemeTokens.of(context);
}
