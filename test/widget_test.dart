import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bssms/main.dart';
import 'package:bssms/data.dart';
import 'package:bssms/screens/auth.dart';

Future<AppData> launch(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final data = await AppData.open();
  await tester.binding.setSurfaceSize(const Size(800, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(BssmsApp(data: data));
  expect(find.byType(SplashScreen), findsOneWidget);
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  expect(find.byType(LoginScreen), findsOneWidget);
  return data;
}

void main() {
  testWidgets('Admin login and transaction calculation, reset and insert',
      (tester) async {
    final data = await launch(tester);
    await tester.tap(find.text('Use admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Admin dashboard'), findsOneWidget);
    await tester.tap(find.text('New Subscription'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Calculate'));
    await tester.pumpAndSettle();
    expect(find.text('Select a software service.'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Microsoft 365').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '6');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Calculate'));
    await tester.pumpAndSettle();
    expect(find.text('30.000 OMR'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(find.text('— OMR'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ZeroBounce').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '2');
    final initialCount = data.records.length;
    await tester.tap(find.widgetWithText(ElevatedButton, 'Insert Record'));
    await tester.pumpAndSettle();
    expect(data.records.length, initialCount + 1);
    expect(data.records.last.total, 20.0);
  });

  testWidgets('Staff report has no update or delete controls', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Use staff'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Staff dashboard'), findsOneWidget);
    await tester.tap(find.text('Report View'));
    await tester.pumpAndSettle();
    expect(find.text('Staff User • Read-only access'), findsOneWidget);
    expect(find.text('Update'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });
}
