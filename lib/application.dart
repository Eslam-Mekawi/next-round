import 'package:flutter/material.dart';

/// The state of one job application.
enum ApplicationStatus { applied, replied, interview, rejected }

/// The text we show for each status.
String statusLabel(ApplicationStatus status) {
  switch (status) {
    case ApplicationStatus.applied:
      return 'Applied';
    case ApplicationStatus.replied:
      return 'Replied';
    case ApplicationStatus.interview:
      return 'Interview';
    case ApplicationStatus.rejected:
      return 'Rejected';
  }
}

/// One job application: where I applied, for what, when, and where it stands.
class JobApplication {
  JobApplication({
    required this.company,
    required this.role,
    DateTime? dateApplied,
    this.status = ApplicationStatus.applied,
    this.reason = '',
  }) : dateApplied = dateApplied ?? DateTime.now();

  /// The company name, for example "Vodafone".
  String company;

  /// The job title, for example "Flutter developer".
  String role;

  /// The day I sent the application.
  DateTime dateApplied;

  /// Where the application stands now.
  ApplicationStatus status;

  /// The reason or the feedback I got, for example "weak English".
  /// Empty when I did not write anything.
  String reason;

  /// How many days passed since the day I applied.
  int daysWaiting(DateTime now) => daysBetween(dateApplied, now);

  /// true when nobody answered and [days] days have passed since I applied.
  /// An interview or a rejection is an answer already, so those are never quiet.
  bool isQuiet(DateTime now, int days) {
    if (status == ApplicationStatus.interview ||
        status == ApplicationStatus.rejected) {
      return false;
    }
    return daysWaiting(now) >= days;
  }

  /// Turns the application into a Map so it can be saved as text (JSON).
  Map<String, dynamic> toJson() => {
        'company': company,
        'role': role,
        'dateApplied': dateApplied.toIso8601String(),
        'status': status.name,
        'reason': reason,
      };

  /// Builds an application back from a Map that was loaded from saved text.
  factory JobApplication.fromJson(Map<String, dynamic> json) {
    final rawDate = json['dateApplied'] as String?;
    return JobApplication(
      company: json['company'] as String,
      role: json['role'] as String,
      dateApplied: rawDate == null ? null : DateTime.parse(rawDate),
      status: statusFromName(json['status'] as String?),
      reason: (json['reason'] as String?) ?? '',
    );
  }
}

/// Finds a status by the name we saved. An unknown name becomes "applied".
ApplicationStatus statusFromName(String? name) {
  for (final status in ApplicationStatus.values) {
    if (status.name == name) return status;
  }
  return ApplicationStatus.applied;
}

/// How many applications are in each status.
Map<ApplicationStatus, int> countByStatus(List<JobApplication> list) {
  final counts = <ApplicationStatus, int>{};
  for (final status in ApplicationStatus.values) {
    counts[status] = 0;
  }
  for (final application in list) {
    counts[application.status] = (counts[application.status] ?? 0) + 1;
  }
  return counts;
}

/// How many whole days passed between [from] and [to].
/// We compare the days only, so the time of day does not matter.
int daysBetween(DateTime from, DateTime to) {
  final start = DateTime(from.year, from.month, from.day);
  final end = DateTime(to.year, to.month, to.day);
  return end.difference(start).inDays;
}

/// Writes a date as year-month-day, for example 2026-12-03.
String formatDate(DateTime d) {
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}

/// One reason that keeps coming back, and how many times it came up.
class ReasonCount {
  ReasonCount({required this.reason, required this.count});

  /// The text of the reason, as I wrote it the first time.
  final String reason;

  /// How many applications mention this reason.
  final int count;
}

/// Makes a reason easy to compare: small letters, one space between the words,
/// and no dots or commas. "Weak English." and "weak english" become the same.
String cleanReason(String text) {
  final noMarks = text.toLowerCase().replaceAll(RegExp(r'[.,!;:]+'), '');
  return noMarks.trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Collects the reasons that keep coming back, the most frequent first.
/// Two reasons that look the same after cleanReason are counted together.
List<ReasonCount> topReasons(List<JobApplication> list) {
  final counts = <String, int>{};
  final firstText = <String, String>{};
  for (final application in list) {
    final text = application.reason.trim();
    if (text.isEmpty) continue;
    final key = cleanReason(text);
    if (key.isEmpty) continue;
    counts[key] = (counts[key] ?? 0) + 1;
    firstText.putIfAbsent(key, () => text);
  }

  final result = <ReasonCount>[];
  for (final entry in counts.entries) {
    result.add(ReasonCount(reason: firstText[entry.key]!, count: entry.value));
  }
  result.sort((a, b) {
    if (a.count != b.count) return b.count.compareTo(a.count);
    return a.reason.toLowerCase().compareTo(b.reason.toLowerCase());
  });
  return result;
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

/// A short text about the waiting time, for example "Applied today",
/// "Applied 1 day ago" or "Applied 12 days ago".
String waitingText(JobApplication application, DateTime now) {
  final days = application.daysWaiting(now);
  if (days <= 0) return 'Applied today';
  if (days == 1) return 'Applied 1 day ago';
  return 'Applied $days days ago';
}
