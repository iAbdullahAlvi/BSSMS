import 'package:flutter/material.dart';
import '../data.dart';
import '../widgets.dart';

// Shared dropdown and duration widgets keep the Insert and Update forms consistent.
class SubscriptionFields extends StatelessWidget {
  final String? software;
  final TextEditingController duration;
  final ValueChanged<String?> onSoftware;
  final VoidCallback onDuration;
  final bool enabled;

  const SubscriptionFields({super.key, required this.software, required this.duration,
    required this.onSoftware, required this.onDuration, this.enabled = true});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            value: software,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Software service'),
            items: softwareFees.keys.map((name) =>
              DropdownMenuItem(value: name, child: Text(name))).toList(),
            onChanged: enabled ? onSoftware : null,
            validator: (value) => value == null ? 'Select a software service.' : null,
          ),
          const SizedBox(height: 14),
          // Fee is derived from the selected service, so it cannot be edited.
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Monthly fee (OMR)',
              suffixIcon: Icon(Icons.lock_outline, size: 19)),
            child: Text(software == null ? '—' : softwareFees[software]!.toStringAsFixed(3)),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: duration,
            enabled: enabled,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Duration (months)',
              helperText: 'Between 1 and 120 whole months'),
            validator: validateDuration,
            onChanged: (_) => onDuration(),
          ),
        ],
      );
}

class TransactionScreen extends StatefulWidget {
  final AppData data;
  const TransactionScreen({super.key, required this.data});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final formKey = GlobalKey<FormState>();
  final duration = TextEditingController();
  String? software;
  double? total;
  bool saving = false;
  int resetCount = 0;

  // CALCULATE: multiply the illustrative monthly fee by the number of months.
  void calculate() {
    if (!formKey.currentState!.validate()) return;
    setState(() => total = softwareFees[software]! * int.parse(duration.text.trim()));
  }

  // RESET: remove all values, validation messages and the calculated total.
  void reset() {
    formKey.currentState!.reset();
    duration.clear();
    setState(() {
      software = null;
      total = null;
      resetCount++;
    });
  }

  // INSERT: validate again and calculate the cost before saving.
  Future<void> insert() async {
    if (!formKey.currentState!.validate()) return;
    final selected = software!;
    final months = int.parse(duration.text.trim());
    setState(() {
      total = softwareFees[selected]! * months;
      saving = true;
    });
    try {
      await widget.data.insert(selected, months);
      if (!mounted) return;
      reset();
      showMessage(context, 'Subscription record inserted.');
    } catch (_) {
      if (mounted) showMessage(context, 'Unable to save record. Please try again.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: baseerahHeader('Transaction'),
        body: ScreenBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('New Subscription', style: TextStyle(
                color: navy, fontWeight: FontWeight.bold, fontSize: 26)),
              const SizedBox(height: 6),
              const Text('Choose a service and enter its subscription duration.'),
              const SizedBox(height: 20),
              Panel(child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SubscriptionFields(
                      key: ValueKey(resetCount),
                      software: software,
                      duration: duration,
                      enabled: !saving,
                      onSoftware: (value) => setState(() { software = value; total = null; }),
                      onDuration: () => setState(() => total = null),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: navy, borderRadius: BorderRadius.circular(14)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Total subscription cost', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(total == null ? '— OMR' : money(total!),
                          style: const TextStyle(color: orange, fontSize: 29, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Monthly fee × duration', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(label: 'Calculate', icon: Icons.calculate_outlined,
                      onPressed: saving ? null : calculate),
                    const SizedBox(height: 10),
                    PrimaryButton(label: saving ? 'Saving…' : 'Insert Record', icon: Icons.save_outlined,
                      onPressed: saving ? null : insert),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: saving ? null : reset,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 12),
              const Text('Prices are example values for academic demonstration.',
                style: TextStyle(color: Colors.black54, fontSize: 12)),
            ],
          ),
        ),
      );
}

class ReportScreen extends StatefulWidget {
  final AppData data;
  final DemoUser user;
  const ReportScreen({super.key, required this.data, required this.user});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool saving = false;

  // UPDATE: open a separate editing dialog only after an administrator presses Update.
  Future<void> update(Subscription record) async {
    if (!widget.user.isAdmin || saving) return;
    final updated = await showDialog<Subscription>(
      context: context,
      builder: (_) => EditSubscriptionDialog(record: record),
    );
    if (updated == null || !mounted) return;
    setState(() => saving = true);
    try {
      await widget.data.update(widget.user, record.id, updated.software, updated.months);
      if (mounted) showMessage(context, 'Subscription record updated.');
    } catch (_) {
      if (mounted) showMessage(context, 'Unable to update record.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  // DELETE: request confirmation before permanently removing a saved record.
  Future<void> delete(Subscription record) async {
    if (!widget.user.isAdmin || saving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete record?'),
        content: Text('Remove ${record.software} (#${record.id})?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => saving = true);
    try {
      await widget.data.delete(widget.user, record.id);
      if (mounted) showMessage(context, 'Subscription record deleted.');
    } catch (_) {
      if (mounted) showMessage(context, 'Unable to delete record.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: baseerahHeader('Report View'),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Subscription Records', style: TextStyle(
                      fontSize: 25, fontWeight: FontWeight.bold, color: navy)),
                    const SizedBox(height: 5),
                    Text(widget.user.isAdmin ? 'Administrator • Update or delete records'
                      : 'Staff User • Read-only access'),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(14)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${widget.data.records.length} records • Total expenditure',
                          style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 4),
                        Text(money(widget.data.totalExpenditure), style: const TextStyle(
                          color: orange, fontWeight: FontWeight.bold, fontSize: 26)),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    // REPORT VIEW: records are displayed as read-only cards.
                    Expanded(
                      child: widget.data.records.isEmpty
                        ? const Center(child: Text('No subscription records available.'))
                        : ListView.separated(
                            itemCount: widget.data.records.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final record = widget.data.records[index];
                              return Panel(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('RECORD #${record.id.toString().padLeft(3, '0')}',
                                    style: const TextStyle(color: teal, fontSize: 11, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 5),
                                  Text(record.software, style: const TextStyle(
                                    color: navy, fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text('${money(record.monthlyFee)} / month  •  ${record.months} months'),
                                  const SizedBox(height: 5),
                                  Text(money(record.total), style: const TextStyle(
                                    color: teal, fontSize: 19, fontWeight: FontWeight.bold)),
                                  // Hide edit and deletion controls for staff.
                                  if (widget.user.isAdmin) ...[
                                    const SizedBox(height: 10),
                                    Wrap(spacing: 8, children: [
                                      OutlinedButton.icon(
                                        onPressed: saving ? null : () => update(record),
                                        icon: const Icon(Icons.edit_outlined, size: 18),
                                        label: const Text('Update'),
                                      ),
                                      TextButton.icon(
                                        onPressed: saving ? null : () => delete(record),
                                        style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
                                        icon: const Icon(Icons.delete_outline, size: 18),
                                        label: const Text('Delete'),
                                      ),
                                    ]),
                                  ],
                                ],
                              ));
                            },
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class EditSubscriptionDialog extends StatefulWidget {
  final Subscription record;
  const EditSubscriptionDialog({super.key, required this.record});

  @override
  State<EditSubscriptionDialog> createState() => _EditSubscriptionDialogState();
}

class _EditSubscriptionDialogState extends State<EditSubscriptionDialog> {
  final formKey = GlobalKey<FormState>();
  late String software;
  late TextEditingController duration;

  @override
  void initState() {
    super.initState();
    // Fill the editable form with the current record values.
    software = widget.record.software;
    duration = TextEditingController(text: widget.record.months.toString());
  }

  @override
  void dispose() {
    duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final months = int.tryParse(duration.text.trim());
    final valid = validateDuration(duration.text) == null;
    return AlertDialog(
      title: Text('Update record #${widget.record.id}'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SubscriptionFields(
                  software: software,
                  duration: duration,
                  onSoftware: (value) => setState(() => software = value!),
                  onDuration: () => setState(() {}),
                ),
                const SizedBox(height: 14),
                Text('Total: ${valid ? money(softwareFees[software]! * months!) : '— OMR'}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: teal)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(context, Subscription(widget.record.id, software,
              int.parse(duration.text.trim())));
          },
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}
