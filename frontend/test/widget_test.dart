import 'package:carpooling/main.dart';
import 'package:carpooling/models/ride.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ETH inputs preserve wei precision', () {
    expect(parseEth('0,000000000000000001'), BigInt.one);
    expect(eth(parseEth('1.0020')!), '1,002 ETH');
    expect(parseEth('0.0000000000000000001'), isNull);
    expect(parseEth('-1'), isNull);
  });

  testWidgets('booking requires confirmation and reduces capacity once', (
    tester,
  ) async {
    await tester.pumpWidget(const CarpoolingApp());
    await tester.tap(find.text('Réserver').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('0,004 ETH'), findsWidgets);
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect(find.text('Place réservée'), findsOneWidget);
    expect(find.textContaining('2 places'), findsOneWidget);
    expect(find.text('Réserver'), findsOneWidget);
  });

  testWidgets('publish validates required fields and creates a driver ride', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CarpoolingApp());
    await tester.tap(find.text('Publier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publier le trajet'));
    await tester.pumpAndSettle();
    expect(find.text('Champ obligatoire'), findsNWidgets(2));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Lyon');
    await tester.enterText(fields.at(1), 'Dijon');
    await tester.enterText(fields.at(3), '0');
    await tester.enterText(fields.at(4), '0,001');
    final date = tester.state<FormFieldState<DateTime>>(
      find.byType(FormField<DateTime>),
    );
    date.didChange(DateTime.now().add(const Duration(minutes: 30)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Publier le trajet'));
    await tester.tap(find.text('Publier le trajet'));
    await tester.pumpAndSettle();
    expect(find.text('Lyon → Dijon'), findsOneWidget);
    expect(find.text('Votre trajet'), findsOneWidget);
  });
}
