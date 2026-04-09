import 'package:flutter_test/flutter_test.dart';
import 'package:planner/main.dart';

void main() {
  testWidgets('PlannerUvApp renders simulation screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PlannerUvApp());
    await tester.pumpAndSettle();

    expect(find.text('Planner UV'), findsOneWidget);
    expect(find.text('Simulation'), findsOneWidget);
    expect(find.text('Optimiser'), findsOneWidget);
    expect(find.text('Règle métier'), findsOneWidget);
    expect(find.text('Aperçu des paliers'), findsOneWidget);
  });

  testWidgets('simulation form shows validation errors when empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PlannerUvApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Optimiser'));
    await tester.pumpAndSettle();

    expect(find.text('Entre ton solde UV.'), findsOneWidget);
    expect(find.text('Entre le nombre de jours restants.'), findsOneWidget);
  });
}

