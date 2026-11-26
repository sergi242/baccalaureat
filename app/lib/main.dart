import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'state/profile_controller.dart';
import 'state/settings_controller.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  runApp(PetitBacApp(prefs: prefs));
}

class PetitBacApp extends StatelessWidget {
  const PetitBacApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsController(prefs)),
        ChangeNotifierProvider(create: (_) => ProfileController(prefs)),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Petit Bac',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: settings.languageCode == null
              ? null
              : Locale(settings.languageCode!),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Selector<ProfileController, bool>(
            selector: (_, p) => p.hasPseudo,
            builder: (_, hasPseudo, _) =>
                hasPseudo ? const HomeShell() : const OnboardingScreen(),
          ),
        ),
      ),
    );
  }
}
