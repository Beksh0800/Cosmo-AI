import 'package:flutter/material.dart';

import '../services/locale_service.dart';

class LocaleController extends ChangeNotifier {
  LocaleController() {
    _load();
  }

  Locale? _preferredLocale;

  Locale? get preferredLocale => _preferredLocale;

  Future<void> _load() async {
    _preferredLocale = await LocaleService.loadLocale();
    notifyListeners();
  }

  Future<void> setLocale(Locale? locale) async {
    _preferredLocale = locale;
    notifyListeners();
    await LocaleService.saveLocale(locale);
  }
}

class LocaleControllerScope extends InheritedNotifier<LocaleController> {
  const LocaleControllerScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleControllerScope>();
    assert(scope != null, 'LocaleControllerScope not found in widget tree');
    return scope!.notifier!;
  }
}
