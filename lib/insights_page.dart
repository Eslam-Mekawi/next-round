import 'package:flutter/material.dart';

import 'application.dart';

/// A screen with the reasons that keep coming back, so I know what to work on
/// before I send the next application.
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key, required this.applications});

  /// All the applications. We only look at the ones that have a reason.
  final List<JobApplication> applications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reasons = topReasons(applications);
    final withReason =
        applications.where((a) => a.reason.trim().isNotEmpty).length;

    return Scaffold(
      appBar: AppBar(title: const Text('What to improve')),
      body: reasons.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No reasons yet. When a company tells you why, write it '
                  'on the application and it will show up here.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('${reasons.length} different reasons',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('From $withReason applications with feedback',
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 16),
                for (final reason in reasons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(reason.reason)),
                            Text(
                              '${reason.count}x',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // The longest bar belongs to the most frequent reason.
                        // It grows in when the screen opens.
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: 0,
                            end: reason.count / reasons.first.count,
                          ),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) => ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
