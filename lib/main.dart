import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'screens/setup_screen.dart';
import 'state/locale_controller.dart';
import 'services/openrouter_service.dart';
import 'theme/cosmic_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint('Warning: Could not load .env file: $e');
  }
  
  final localeController = LocaleController();
  runApp(
    MultiProvider(
      providers: [
        Provider<OpenRouterService>(
          create: (_) => OpenRouterService(),
        ),
        ChangeNotifierProvider.value(
          value: localeController,
        ),
      ],
      child: const CosmoAIApp(),
    ),
  );
}

class CosmoAIApp extends StatelessWidget {
  const CosmoAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = Provider.of<LocaleController>(context);
    
    return LocaleControllerScope(
      controller: localeController,
      child: MaterialApp(
        title: 'Cosmo AI',
        debugShowCheckedModeBanner: false,
        locale: localeController.preferredLocale,
        localeResolutionCallback: (deviceLocale, supportedLocales) {
          final preferred = localeController.preferredLocale;
          if (preferred != null) return preferred;

          if (deviceLocale != null) {
            for (final locale in supportedLocales) {
              if (locale.languageCode == deviceLocale.languageCode) {
                return locale;
              }
            }
          }

          return const Locale('kk');
        },
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: ThemeMode.system,
        theme: CosmicTheme.lightTheme,
        darkTheme: CosmicTheme.darkTheme,
        home: const SetupScreen(),
      ),
    );
  }
}
