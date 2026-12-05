import 'package:flutter/material.dart';

import 'application.dart';
import 'application_dialog.dart';

/// Everything about one application, with the buttons to change or delete it.
class ApplicationDetailPage extends StatefulWidget {
  const ApplicationDetailPage({
    super.key,
    required this.application,
    required this.onSave,
    required this.onDelete,
  });

  /// The application we show.
  final JobApplication application;

  /// Called when the application is changed, so the list can save it.
  final ValueChanged<JobApplication> onSave;

  /// Called when the application is deleted.
  final VoidCallback onDelete;

  @override
  State<ApplicationDetailPage> createState() => _ApplicationDetailPageState();
}

class _ApplicationDetailPageState extends State<ApplicationDetailPage> {
  /// The current values. They change when the form is saved.
  late JobApplication _application;

  @override
  void initState() {
    super.initState();
    _application = widget.application;
  }

  /// Opens the form with the old values and keeps the answer.
  Future<void> _edit() async {
    final result = await showDialog<JobApplication>(
      context: context,
      builder: (context) => ApplicationDialog(application: _application),
    );
    if (result == null) return;
    setState(() => _application = result);
    widget.onSave(result);
  }

  /// Asks first, then deletes the application and closes this screen.
  Future<void> _delete() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this application?'),
        content: Text(_application.company + ' - ' + _application.role),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    widget.onDelete();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = statusColor(_application.status);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: _edit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _FadeIn(delayMs: 0, child: _buildHeader(theme, color, now)),
          const SizedBox(height: 16),
          _FadeIn(delayMs: 80, child: _buildInfo(theme, now)),
        ],
      ),
    );
  }

  /// The big card at the top: the company, the role and the status.
  Widget _buildHeader(ThemeData theme, Color color, DateTime now) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.secondaryContainer,
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(iconForStatus(_application.status), color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _application.company,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(_application.role, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel(_application.status),
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                Text(waitingText(_application, now),
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The details under the header: the date, the status and the reason.
  Widget _buildInfo(ThemeData theme, DateTime now) {
    final quiet = _application.isQuiet(now, 14);
    final reason = _application.reason.trim();
    return Column(
      children: [
        if (quiet)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              elevation: 0,
              color: Colors.orange.withOpacity(0.15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading:
                    const Icon(Icons.hourglass_bottom, color: Colors.orange),
                title: const Text('No answer for a while'),
                subtitle: Text(
                  'Waiting ' +
                      _application.daysWaiting(now).toString() +
                      ' days. Maybe follow up.',
                ),
              ),
            ),
          ),
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row(theme, 'Applied on', formatDate(_application.dateApplied)),
                const Divider(height: 24),
                _row(theme, 'Status', statusLabel(_application.status)),
                const Divider(height: 24),
                Text('Reason or feedback', style: theme.textTheme.labelMedium),
                const SizedBox(height: 6),
                Text(
                  reason.isEmpty ? 'Nothing written yet.' : reason,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// One line with a small label on the left and the value on the right.
  Widget _row(ThemeData theme, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

/// A small helper that fades a widget in and lifts it up when it first shows.
class _FadeIn extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _FadeIn({required this.child, this.delayMs = 0});

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(_fade),
        child: widget.child,
      ),
    );
  }
}
