import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Строки интерфейса, которые пакет показывает самостоятельно.
///
/// Поведение по умолчанию — русские подписи ([RuUIKitStrings]). Приложение
/// может зарегистрировать `LocalizationsDelegate<UIKitStrings>` в дереве
/// локализации и подставить свои строки (или подключить свою l10n-систему),
/// не завися от словарей приложения-потребителя. Все остальные подписи компонентов
/// остаются явными параметрами, как требует контракт `design/README.md`.
abstract class UIKitStrings {
  const UIKitStrings();

  String get back;
  String get cancel;
  String get done;
  String get dismiss;
  String get colorDefault;
  String get periodDialogTitle;
  String get periodMonth;
  String get periodYear;
  String get periodAll;

  /// Подпись начала произвольного диапазона в диалоге периода.
  String get periodFrom => 'С';

  /// Подпись конца произвольного диапазона в диалоге периода.
  String get periodTo => 'По';

  /// Подпись ручного курса для семантики `AppExchangeRateText`.
  String get manualRate => 'Вручную';

  /// Строки из дерева локализации; вне делегата — [RuUIKitStrings].
  static UIKitStrings of(BuildContext context) =>
      Localizations.of<UIKitStrings>(context, UIKitStrings) ??
      const RuUIKitStrings();

  static const LocalizationsDelegate<UIKitStrings> delegate =
      _UIKitStringsDelegate();
}

/// Русские значения по умолчанию для строк пакета.
final class RuUIKitStrings extends UIKitStrings {
  const RuUIKitStrings();

  @override
  String get back => 'Назад';
  @override
  String get cancel => 'Отмена';
  @override
  String get done => 'Готово';
  @override
  String get dismiss => 'Закрыть';
  @override
  String get colorDefault => 'По умолчанию';
  @override
  String get periodDialogTitle => 'Период';
  @override
  String get periodMonth => 'Месяц';
  @override
  String get periodYear => 'Год';
  @override
  String get periodAll => 'Всё время';
  @override
  String get periodFrom => 'С';
  @override
  String get periodTo => 'По';
  @override
  String get manualRate => 'Вручную';
}

class _UIKitStringsDelegate extends LocalizationsDelegate<UIKitStrings> {
  const _UIKitStringsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ru';

  @override
  Future<UIKitStrings> load(Locale locale) =>
      SynchronousFuture<UIKitStrings>(const RuUIKitStrings());

  @override
  bool shouldReload(_UIKitStringsDelegate old) => false;
}
