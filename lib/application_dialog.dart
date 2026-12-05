import 'package:flutter/material.dart';

import 'application.dart';

/// The form we show to add a new application, or to change one.
class ApplicationDialog extends StatefulWidget {
  const ApplicationDialog({super.key, this.application});

  /// When this is not null, the form starts with the old values.
  final JobApplication? application;

  @override
  State<ApplicationDialog> createState() => _ApplicationDialogState();
}

class _ApplicationDialogState extends State<ApplicationDialog> {
  late final TextEditingController _company;
  late final TextEditingController _role;
  late final TextEditingController _reason;
  late ApplicationStatus _status;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    // Empty for a new application, or the old values when we edit one.
    final old = widget.application;
    _company = TextEditingController(text: old?.company ?? '');
    _role = TextEditingController(text: old?.role ?? '');
    _reason = TextEditingController(text: old?.reason ?? '');
    _status = old?.status ?? ApplicationStatus.applied;
    _date = old?.dateApplied ?? DateTime.now();
  }

  @override
  void dispose() {
    _company.dispose();
    _role.dispose();
    _reason.dispose();
    super.dispose();
  }

  /// Opens the calendar so the day of the application can be changed.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// Checks the two text fields, then closes the form with the application.
  void _submit() {
    final company = _company.text.trim();
    final role = _role.text.trim();
    if (company.isEmpty || role.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write the company and the role')),
      );
      return;
    }
    Navigator.pop(
      context,
      JobApplication(
        company: company,
        role: role,
        dateApplied: _date,
        status: _status,
        reason: _reason.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.application == null ? 'New application' : 'Edit application',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _company,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Company',
                hintText: 'Vodafone',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _role,
              decoration: const InputDecoration(
                labelText: 'Role',
                hintText: 'Flutter developer',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ApplicationStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [
                for (final status in ApplicationStatus.values)
                  DropdownMenuItem(
                    value: status,
                    child: Text(statusLabel(status)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reason,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Reason or feedback (optional)',
                hintText: 'For example: weak English',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Applied on:'),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event, size: 18),
                  label: Text(formatDate(_date)),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.application == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
