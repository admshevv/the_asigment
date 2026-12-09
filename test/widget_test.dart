import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:the_asigment/main.dart';

void main() {
  testWidgets('App starts on the login page', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const StudentApp());
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
  });
}
