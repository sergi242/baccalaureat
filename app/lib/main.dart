import 'package:flutter/services.dart';

import 'audio/sfx.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'online/online_session.dart';
import 'push/push_service.dart';
import 'online/ui/invitation_listener.dart';
import 'state/profile_controller.dart';
import 'state/settings_controller.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/theme/app_theme.dart';
import 'ui/widgets/neon.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  runApp(PetitBacApp(prefs: prefs));
}

final navigatorKey = GlobalKey<NavigatorState>();

class PetitBacApp extends StatefulWidget {
  const PetitBacApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<PetitBacApp> createState() => _PetitBacAppState();
}

class _PetitBacAppState extends State<PetitBacApp> {
  late final settings = SettingsController(widget.prefs);
  late final profile = ProfileController(widget.prefs);
  late final online = OnlineSession(
    widget.prefs,
    settings,
    profile,
    push: createPushService(),
  );

  @override
  void dispose() {
    online.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: profile),
        ChangeNotifierProvider.value(value: online),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) {
          Sfx.enabled = settings.sound;
          return MaterialApp(
            title: 'Petit Bac',
            navigatorKey: navigatorKey,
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
            builder: (context, child) => Stack(
              children: [
                const Positioned.fill(child: AppBackground()),
                InvitationListener(navigatorKey: navigatorKey, child: child!),
              ],
            ),
            home: Selector<ProfileController, bool>(
              selector: (_, p) => p.hasPseudo,
              builder: (_, hasPseudo, _) =>
                  hasPseudo ? const HomeShell() : const OnboardingScreen(),
            ),
          );
        },
      ),
    );
  }
}
