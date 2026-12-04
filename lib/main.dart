import 'package:flutter/material.dart';

import 'application.dart';
import 'application_storage.dart';
import 'insights_page.dart';

void main() {
  runApp(const JobTrackerApp());
}

/// The root of the app: it sets the colors and opens the list of applications.
class JobTrackerApp extends StatelessWidget {
  const JobTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NextRound',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const ApplicationsPage(),
    );
  }
}

/// The color we use for each status.
Color statusColor(ApplicationStatus status) {
  switch (status) {
    case ApplicationStatus.applied:
      return Colors.blue;
    case ApplicationStatus.replied:
      return Colors.orange;
    case ApplicationStatus.interview:
      return Colors.green;
    case ApplicationStatus.rejected:
      return Colors.grey;
  }
}

/// A small picture for each status.
IconData iconForStatus(ApplicationStatus status) {
  switch (status) {
    case ApplicationStatus.applied:
      return Icons.send;
    case ApplicationStatus.replied:
      return Icons.mark_email_read;
    case ApplicationStatus.interview:
      return Icons.groups;
    case ApplicationStatus.rejected:
      return Icons.block;
  }
}

/// The main screen: a summary of the statuses, the filter and the list.
class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({super.key});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  /// Handles saving and loading the applications on the device.
  final ApplicationStorage _storage = ApplicationStorage();

  /// Every application, as it is saved on the device.
  final List<JobApplication> _applications = [];

  /// The status we show now. null means "All".
  ApplicationStatus? _filter;

  /// true when the oldest application is shown first.
  bool _oldestFirst = false;

  /// The text typed in the search box. Empty means "show all".
  String _search = '';

  /// Lets us read and clear the search box.
  final TextEditingController _searchController = TextEditingController();

  /// How many days without an answer we call "quiet".
  static const int _quietDays = 14;

  /// true while the saved applications are still loading.
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Reads the saved applications when the screen opens.
  Future<void> _load() async {
    final saved = await _storage.load();
    setState(() {
      _applications
        ..clear()
        ..addAll(saved);
      _loading = false;
    });
  }

  /// Saves the list after every change.
  Future<void> _save() => _storage.save(_applications);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// The applications we show now, after the filter, the search and the sort.
  List<JobApplication> get _visible {
    final text = _search.trim().toLowerCase();
    var list = _filter == null
        ? List<JobApplication>.of(_applications)
        : _applications.where((a) => a.status == _filter).toList();
    if (text.isNotEmpty) {
      list = list
          .where((a) =>
              a.company.toLowerCase().contains(text) ||
              a.role.toLowerCase().contains(text))
          .toList();
    }
    list.sort((a, b) => _oldestFirst
        ? a.dateApplied.compareTo(b.dateApplied)
        : b.dateApplied.compareTo(a.dateApplied));
    return list;
  }

  /// Opens the form to add an application, or to change one
  /// when [index] is given.
  Future<void> _showEditor({int? index}) async {
    final result = await showDialog<JobApplication>(
      context: context,
      builder: (context) => ApplicationDialog(
        application: index == null ? null : _applications[index],
      ),
    );
    if (result == null) return;
    setState(() {
      if (index == null) {
        _applications.add(result); // a new application
      } else {
        _applications[index] = result; // the same one, with new values
      }
    });
    await _save();
  }

  /// Removes one application and shows an Undo button for a few seconds.
  void _delete(JobApplication application) {
    final index = _applications.indexOf(application);
    setState(() => _applications.remove(application));
    _save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${application.company}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _applications.insert(index, application));
            _save();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Applications'),
        actions: [
          // One tap changes the order of the list.
          IconButton(
            icon: const Icon(Icons.swap_vert),
            tooltip: _oldestFirst ? 'Newest first' : 'Oldest first',
            onPressed: () => setState(() => _oldestFirst = !_oldestFirst),
          ),
          // Opens the screen with the reasons that keep coming back.
          IconButton(
            icon: const Icon(Icons.insights),
            tooltip: 'What to improve',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      InsightsPage(applications: _applications),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add application'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSummary(),
                _buildFilterRow(),
                _buildSearchBox(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: visible.isEmpty
                        ? const _EmptyState(key: ValueKey('empty'))
                        : _buildList(visible),
                  ),
                ),
              ],
            ),
    );
  }

  /// A small card with the number of applications in each status.
  Widget _buildSummary() {
    final theme = Theme.of(context);
    final counts = countByStatus(_applications);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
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
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_applications.length} applications',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final status in ApplicationStatus.values)
                    Column(
                      children: [
                        // The number grows in when it changes.
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: Text(
                            '${counts[status]}',
                            key: ValueKey('${status.name}-${counts[status]}'),
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(statusLabel(status),
                            style: theme.textTheme.labelSmall),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A row of buttons to show one status, or All.
  Widget _buildFilterRow() {
    final options = <ApplicationStatus?>[null, ...ApplicationStatus.values];
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(option == null ? 'All' : statusLabel(option)),
                selected: _filter == option,
                onSelected: (_) => setState(() => _filter = option),
              ),
            ),
        ],
      ),
    );
  }

  /// A small box to find an application by the company or the role.
  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _search = value),
        decoration: InputDecoration(
          hintText: 'Search company or role',
          isDense: true,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear search',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _search = '');
                  },
                ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  /// The list of applications, or a short message when it is empty.
  Widget _buildList(List<JobApplication> visible) {
    if (visible.isEmpty) return const _EmptyState(key: ValueKey('empty'));
    final now = DateTime.now();
    return ListView.separated(
      key: const ValueKey('list'),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
      itemCount: visible.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _FadeSlideIn(
        index: index,
        child: _buildTile(visible[index], now),
      ),
    );
  }

  /// One application card.
  Widget _buildTile(JobApplication application, DateTime now) {
    final color = statusColor(application.status);
    // true when this company never answered for a long time.
    final quiet = application.isQuiet(now, _quietDays);
    return Dismissible(
      key: ObjectKey(application),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _delete(application),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          // Tapping a row opens the same form with the old values.
          onTap: () => _showEditor(index: _applications.indexOf(application)),
          leading: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(iconForStatus(application.status), color: color),
          ),
          title: Text(
            application.company,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(application.role),
              const SizedBox(height: 2),
              Text('Applied ${formatDate(application.dateApplied)}'),
              if (application.reason.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Reason: ${application.reason.trim()}',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
              if (quiet)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'No reply for ${application.daysWaiting(now)} days',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          isThreeLine: true,
          trailing: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              statusLabel(application.status),
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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

/// The screen we show when the list is empty.
class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.work_outline,
                size: 40,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text('No applications yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Tap "Add application" after you apply somewhere.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Fades a row in and moves it up a little when the list appears.
/// The rows come one after another, because each row waits a bit longer.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.index, required this.child});

  /// The place of the row in the list. It makes the delay longer
  /// for every row.
  final int index;

  /// The row we animate.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = (index * 30).clamp(0, 300).toInt();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 220 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 14),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
