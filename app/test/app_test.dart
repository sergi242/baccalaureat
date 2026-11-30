import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petit_bac/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The animated background never settles: advance time instead.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('onboarding, home, then a quick game round', (tester) async {
    SharedPreferences.setMockInitialValues({
      'settings.v1': '{"languageCode":"fr","haptics":false,"sound":false}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PetitBacApp(prefs: prefs));
    await settle(tester);

    // First screen: create an account, play without one, or sign in.
    expect(find.text('Créer un compte'), findsOneWidget);
    await tester.tap(find.text('Jouer sans compte'));
    await settle(tester);
    expect(find.text("Comment t'appelles-tu ?"), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Sam');
    await tester.pump();
    // Pseudo, country (guessed from the phone), avatar.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Continuer'));
      await settle(tester);
    }
    await tester.tap(find.text("C'est parti !"));
    await settle(tester);

    expect(find.text('Salut Sam !'), findsOneWidget);
    expect(find.text('Duel Room'), findsOneWidget);
    expect(find.text('Défis'), findsWidgets);

    // Quick play: letter draw, then the answer grid with a STOP button.
    await tester.runAsync(() async {
      await tester.tap(find.text('JOUER'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('STOP'), findsOneWidget);
    expect(find.text('Pays'), findsOneWidget);
    expect(find.textContaining('Remplis toutes les cases'), findsOneWidget);

    // Leave the game.
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Quitter'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Salut Sam !'), findsOneWidget);
  });
}
