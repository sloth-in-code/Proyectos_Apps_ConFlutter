import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_de_gastos/main.dart';

void main() {
  testWidgets('App launches and renders Home Screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is present.
    expect(find.text('Gestor de Gastos'), findsWidgets);
  });
}
