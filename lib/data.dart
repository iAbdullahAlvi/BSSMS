import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Illustrative monthly charges, not actual vendor prices.
const Map<String, double> softwareFees = {
  'Microsoft 365': 5.0,
  'Microsoft Power BI': 6.0,
  'Microsoft Power Automate': 8.0,
  'Microsoft Dynamics 365': 25.0,
  'Apollo': 15.0,
  'ZeroBounce': 10.0,
};

String money(double amount) => '${amount.toStringAsFixed(3)} OMR';

// Used by both the transaction form and the update dialog.
String? validateDuration(String? value) {
  final months = int.tryParse(value?.trim() ?? '');
  if (months == null || months < 1 || months > 120) {
    return 'Enter a whole number from 1 to 120.';
  }
  return null;
}

String? validateEmail(String? value) {
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')) {
    return 'Enter a valid email address.';
  }
  return null;
}

// Each subscription is represented by a small Dart object.
class Subscription {
  final int id;
  final String software;
  final int months;

  const Subscription(this.id, this.software, this.months);

  double get monthlyFee => softwareFees[software]!;
  double get total => monthlyFee * months;

  Map<String, dynamic> toJson() => {
        'id': id,
        'software': software,
        'months': months,
      };

  factory Subscription.fromJson(Map<String, dynamic> json) {
    final record = Subscription(
      json['id'] as int,
      json['software'] as String,
      json['months'] as int,
    );
    if (record.id < 1 ||
        !softwareFees.containsKey(record.software) ||
        validateDuration(record.months.toString()) != null) {
      throw const FormatException('Invalid stored subscription');
    }
    return record;
  }
}

// Demo accounts only: no server, real credentials or production authentication.
class DemoUser {
  final String name;
  final String email;
  final String password;
  final bool isAdmin;

  const DemoUser(this.name, this.email, this.password, this.isAdmin);
  String get role => isAdmin ? 'Administrator' : 'Staff User';
}

class AppData {
  static const storageKey = 'bssms_subscriptions_v1';
  final SharedPreferences? _preferences;

  // Accounts exist in memory for the current app session only.
  final List<DemoUser> users = [
    const DemoUser('Administrator', 'admin@baseerah.example', 'Admin123', true),
    const DemoUser('Staff Member', 'staff@baseerah.example', 'Staff123', false),
  ];

  List<Subscription> records;
  final String? storageWarning;

  AppData._(this._preferences, this.records, {this.storageWarning});

  // Loads saved records; pre-populates samples on the first launch.
  static Future<AppData> open() async {
    const samples = [
      Subscription(1, 'Microsoft 365', 6),
      Subscription(2, 'Microsoft Power BI', 3),
      Subscription(3, 'Apollo', 2),
    ];
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(storageKey);
      final records = saved == null
          ? List<Subscription>.of(samples)
          : (jsonDecode(saved) as List)
              .map((item) =>
                  Subscription.fromJson(item as Map<String, dynamic>))
              .toList();
      return AppData._(prefs, records);
    } catch (_) {
      // Still allow a demonstration if local storage is unavailable.
      return AppData._(null, List<Subscription>.of(samples),
          storageWarning: 'Local storage unavailable. Changes last this session only.');
    }
  }

  DemoUser? login(String email, String password) {
    for (final user in users) {
      if (user.email.toLowerCase() == email.trim().toLowerCase() &&
          user.password == password) {
        return user;
      }
    }
    return null;
  }

  bool emailExists(String email) => users.any(
      (user) => user.email.toLowerCase() == email.trim().toLowerCase());
  void register(String name, String email, String password) {
    if (emailExists(email)) throw StateError('Email already registered.');
    // New users can never register themselves as administrators.
    users.add(DemoUser(name.trim(), email.trim().toLowerCase(), password, false));
  }
  double get totalExpenditure =>
      records.fold(0.0, (sum, record) => sum + record.total);

  // Save a JSON representation of the list on the device.
  // Only replace the visible list after a successful persistent write.
  Future<void> _save(List<Subscription> next) async {
    final prefs = _preferences;
    if (prefs != null) {
      final saved = await prefs.setString(
          storageKey, jsonEncode(next.map((record) => record.toJson()).toList()));
      if (!saved) throw StateError('Could not save records.');
    }
    records = next;
  }

  void _checkSubscription(String software, int months) {
    if (!softwareFees.containsKey(software) ||
        validateDuration(months.toString()) != null) {
      throw StateError('Invalid subscription details.');
    }
  }

  // INSERT: generate a unique ID and add a record.
  Future<void> insert(String software, int months) async {
    _checkSubscription(software, months);
    final nextId = records.fold(0, (max, record) =>
        record.id > max ? record.id : max) + 1;
    await _save([...records, Subscription(nextId, software, months)]);
  }

  // UPDATE: only administrators may replace an existing record.
  Future<void> update(DemoUser user, int id, String software, int months) async {
    if (!user.isAdmin) throw StateError('Administrator access required.');
    _checkSubscription(software, months);
    if (!records.any((record) => record.id == id)) {
      throw StateError('Record not found.');
    }
    await _save(records.map((record) =>
        record.id == id ? Subscription(id, software, months) : record).toList());
  }

  // DELETE: only administrators may remove a record.
  Future<void> delete(DemoUser user, int id) async {
    if (!user.isAdmin) throw StateError('Administrator access required.');
    await _save(records.where((record) => record.id != id).toList());
  }
}
