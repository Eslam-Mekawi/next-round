import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:next_round/application.dart';

void main() {
  test('a new application starts as applied', () {
    final app = JobApplication(company: 'Vodafone', role: 'Flutter developer');
    expect(app.status, ApplicationStatus.applied);
  });

  test('an application survives being saved and loaded', () {
    final app = JobApplication(
      company: 'Vodafone',
      role: 'Flutter developer',
      dateApplied: DateTime(2026, 12, 1),
      status: ApplicationStatus.interview,
    );
    final copy = JobApplication.fromJson(app.toJson());
    expect(copy.company, 'Vodafone');
    expect(copy.role, 'Flutter developer');
    expect(copy.dateApplied, DateTime(2026, 12, 1));
    expect(copy.status, ApplicationStatus.interview);
  });

  test('an old saved application without a status still loads', () {
    final copy = JobApplication.fromJson({
      'company': 'Vodafone',
      'role': 'Flutter developer',
      'dateApplied': '2026-12-01T00:00:00.000',
    });
    expect(copy.status, ApplicationStatus.applied);
  });

  test('daysBetween counts whole days and ignores the time', () {
    expect(daysBetween(DateTime(2026, 12, 1), DateTime(2026, 12, 11)), 10);
    expect(daysBetween(DateTime(2026, 12, 1, 23), DateTime(2026, 12, 2, 1)), 1);
  });

  test('an application with no answer for 14 days is quiet', () {
    final app = JobApplication(
      company: 'Vodafone',
      role: 'Flutter developer',
      dateApplied: DateTime(2026, 11, 1),
    );
    expect(app.isQuiet(DateTime(2026, 12, 1), 14), true);
    expect(app.isQuiet(DateTime(2026, 11, 10), 14), false);
  });

  test('an interview or a rejection is never quiet', () {
    final now = DateTime(2026, 12, 1);
    final interview = JobApplication(
      company: 'Vodafone',
      role: 'Flutter developer',
      dateApplied: DateTime(2026, 11, 1),
      status: ApplicationStatus.interview,
    );
    final rejected = JobApplication(
      company: 'Vodafone',
      role: 'Flutter developer',
      dateApplied: DateTime(2026, 11, 1),
      status: ApplicationStatus.rejected,
    );
    expect(interview.isQuiet(now, 14), false);
    expect(rejected.isQuiet(now, 14), false);
  });

  test('countByStatus counts every status, even the empty ones', () {
    final list = [
      JobApplication(company: 'A', role: 'Developer'),
      JobApplication(
          company: 'B', role: 'Developer', status: ApplicationStatus.replied),
      JobApplication(
          company: 'C', role: 'Developer', status: ApplicationStatus.replied),
      JobApplication(
          company: 'D', role: 'Developer', status: ApplicationStatus.rejected),
    ];
    final counts = countByStatus(list);
    expect(counts[ApplicationStatus.applied], 1);
    expect(counts[ApplicationStatus.replied], 2);
    expect(counts[ApplicationStatus.interview], 0);
    expect(counts[ApplicationStatus.rejected], 1);
  });

  test('statusLabel gives the text we show on the screen', () {
    expect(statusLabel(ApplicationStatus.interview), 'Interview');
    expect(statusLabel(ApplicationStatus.applied), 'Applied');
  });

  test('a reason survives being saved and loaded', () {
    final app = JobApplication(
      company: 'Vodafone',
      role: 'Flutter developer',
      status: ApplicationStatus.rejected,
      reason: 'Weak English',
    );
    final copy = JobApplication.fromJson(app.toJson());
    expect(copy.reason, 'Weak English');
  });

  test('an application without a reason loads with an empty text', () {
    final copy = JobApplication.fromJson({
      'company': 'A',
      'role': 'Developer',
      'dateApplied': '2026-12-01T00:00:00.000',
    });
    expect(copy.reason, '');
  });

  test('cleanReason ignores capitals, dots and extra spaces', () {
    expect(cleanReason('  Weak English. '), 'weak english');
    expect(cleanReason('No  Flutter   experience'), 'no flutter experience');
  });

  test('topReasons counts the same reason together, the biggest first', () {
    final list = [
      JobApplication(company: 'A', role: 'Developer', reason: 'Weak English'),
      JobApplication(company: 'B', role: 'Developer', reason: 'weak english.'),
      JobApplication(
          company: 'C', role: 'Developer', reason: 'No Flutter experience'),
      JobApplication(company: 'D', role: 'Developer'),
    ];
    final reasons = topReasons(list);
    expect(reasons.length, 2);
    expect(reasons.first.reason, 'Weak English');
    expect(reasons.first.count, 2);
    expect(reasons.last.count, 1);
  });

  test('topReasons returns an empty list when nobody wrote a reason', () {
    final list = [JobApplication(company: 'A', role: 'Developer')];
    expect(topReasons(list), isEmpty);
  });

  test('waitingText says how long ago I applied', () {
    final app = JobApplication(
      company: 'Vodafone',
      role: 'Flutter developer',
      dateApplied: DateTime(2026, 12, 1),
    );
    expect(waitingText(app, DateTime(2026, 12, 1)), 'Applied today');
    expect(waitingText(app, DateTime(2026, 12, 2)), 'Applied 1 day ago');
    expect(waitingText(app, DateTime(2026, 12, 13)), 'Applied 12 days ago');
  });

  test('every status has its own color and its own icon', () {
    final colors = ApplicationStatus.values.map(statusColor).toSet();
    final icons = ApplicationStatus.values.map(iconForStatus).toSet();
    expect(colors.length, ApplicationStatus.values.length);
    expect(icons.length, ApplicationStatus.values.length);
  });

  test('a rejection is grey and an interview shows people', () {
    expect(statusColor(ApplicationStatus.rejected), Colors.grey);
    expect(iconForStatus(ApplicationStatus.interview), Icons.groups);
  });
}
