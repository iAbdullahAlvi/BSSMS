import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../widgets.dart';
import 'subscriptions.dart';

class DashboardScreen extends StatefulWidget {
  final AppData data;
  final DemoUser user;
  const DashboardScreen({super.key, required this.data, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Refresh dashboard totals whenever the user returns from a record screen.
  Future<void> openScreen(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Future<void> closeApp() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close BSSMS?'),
        content: Text(widget.data.storageWarning == null
            ? 'This will exit the application. Saved subscription records remain available.'
            : 'This will exit the application. Session-only changes will be lost.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Close')),
        ],
      ),
    );
    if (confirmed != true) return;
    // Android uses the system navigator. Desktop exits the running process.
    if (Platform.isAndroid || Platform.isIOS) {
      await SystemNavigator.pop();
    } else {
      exit(0);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: baseerahHeader(widget.user.isAdmin ? 'Admin dashboard' : 'Staff dashboard'),
        body: ScreenBody(
          maxWidth: 700,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(colors: [navy, teal]),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.user.role.toUpperCase(),
                      style: const TextStyle(color: orange, fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 7),
                    Text('Welcome, ${widget.user.name}',
                      style: const TextStyle(color: Colors.white, fontSize: 23,
                        fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    const Text('Software subscriptions at a glance.',
                      style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 22),
                    const Text('Recorded subscription expenditure',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                    Text(money(widget.data.totalExpenditure), style: const TextStyle(
                      color: Colors.white, fontSize: 29, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('${widget.data.records.length} subscription records',
                      style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              if (widget.data.storageWarning != null) ...[
                const SizedBox(height: 12),
                Text(widget.data.storageWarning!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              const Text('Subscription management', style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
              const SizedBox(height: 12),
              Panel(child: Column(children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(backgroundColor: Color(0xFFE4F0F0),
                      child: Icon(Icons.add_card, color: teal)),
                  title: const Text('New Subscription', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Calculate costs and insert a record'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openScreen(TransactionScreen(data: widget.data)),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(backgroundColor: Color(0xFFE4F0F0),
                      child: Icon(Icons.receipt_long, color: teal)),
                  title: const Text('Report View', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(widget.user.isAdmin
                    ? 'View, update and delete records' : 'View records (read-only)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openScreen(ReportScreen(data: widget.data, user: widget.user)),
                ),
              ])),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: OutlinedButton.icon(
                onPressed: closeApp,
                icon: const Icon(Icons.power_settings_new),
                label: const Text('Close Application'),
              )),
              const SizedBox(height: 10),
              const Center(child: Text('BSSMS • Illustrative prices in OMR',
                style: TextStyle(color: Colors.black54, fontSize: 12))),
            ],
          ),
        ),
      );
}
