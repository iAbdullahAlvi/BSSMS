import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bssms/data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Sample prices and cost calculation are correct', () {
    const record = Subscription(1, 'Microsoft 365', 6);
    expect(record.total, 30.0);
    expect(money(record.total), '30.000 OMR');
    expect(softwareFees.length, 6);
  });

  test('Duration validation accepts boundaries and rejects invalid values', () {
    for (final value in ['1', '120', '6']) {
      expect(validateDuration(value), isNull);
    }
    for (final value in ['', '0', '-1', '121', '2.5', 'abc']) {
      expect(validateDuration(value), isNotNull);
    }
  });

  test('Demo accounts identify roles and registration creates staff', () async {
    final data = await AppData.open();
    expect(data.login('admin@baseerah.example', 'Admin123')!.isAdmin, isTrue);
    expect(data.login('staff@baseerah.example', 'Staff123')!.isAdmin, isFalse);
    expect(data.login('admin@baseerah.example', 'wrong'), isNull);
    data.register('Sample Employee', 'new@example.com', 'Test123');
    expect(data.login('new@example.com', 'Test123')!.isAdmin, isFalse);
    expect(data.emailExists('NEW@example.com'), isTrue);
  });

  test('Insert, update, delete and persisted reload', () async {
    final data = await AppData.open();
    final admin = data.login('admin@baseerah.example', 'Admin123')!;
    final count = data.records.length;
    await data.insert('ZeroBounce', 3);
    final id = data.records.last.id;
    expect(data.records.length, count + 1);
    expect(data.records.last.total, 30.0);
    await data.update(admin, id, 'Apollo', 4);
    expect(data.records.last.total, 60.0);
    final reopened = await AppData.open();
    expect(reopened.records.last.id, id);
    expect(reopened.records.last.software, 'Apollo');
    expect(reopened.records.last.total, 60.0);
    await reopened.delete(admin, id);
    expect(reopened.records.length, count);
    expect((await AppData.open()).records.any((r) => r.id == id), isFalse);
  });

  test('Staff cannot modify or delete records', () async {
    final data = await AppData.open();
    final staff = data.login('staff@baseerah.example', 'Staff123')!;
    final id = data.records.first.id;
    await expectLater(data.update(staff, id, 'Apollo', 2), throwsStateError);
    await expectLater(data.delete(staff, id), throwsStateError);
    expect(data.records.first.software, 'Microsoft 365');
  });

  test('Invalid data is not inserted', () async {
    final data = await AppData.open();
    final count = data.records.length;
    await expectLater(data.insert('Microsoft 365', 0), throwsStateError);
    await expectLater(data.insert('Unknown', 6), throwsStateError);
    expect(data.records.length, count);
  });

  test('An empty report stays empty after reopening', () async {
    final data = await AppData.open();
    final admin = data.login('admin@baseerah.example', 'Admin123')!;
    for (final record in List<Subscription>.of(data.records)) {
      await data.delete(admin, record.id);
    }
    expect((await AppData.open()).records, isEmpty);
  });
}
