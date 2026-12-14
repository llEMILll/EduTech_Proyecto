import 'package:flutter_test/flutter_test.dart';
import 'package:edutech_app/main.dart';

void main() {
  testWidgets('EduTech carga correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const EduTechApp());
    expect(find.text('EduTech - Inicio'), findsOneWidget);
  });
}