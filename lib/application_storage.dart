import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'application.dart';

/// Saves and loads the applications on the device.
///
/// shared_preferences stores small pieces of text, so we turn the list into
/// JSON text before saving it, and turn it back into a list when the app opens.
class ApplicationStorage {
  /// The name we use to find our text inside shared_preferences.
  static const String _key = 'applications';

  /// Loads the saved applications. Returns an empty list the first time.
  Future<List<JobApplication>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => JobApplication.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Saves the whole list, replacing what was saved before.
  Future<void> save(List<JobApplication> applications) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(applications.map((a) => a.toJson()).toList());
    await prefs.setString(_key, text);
  }
}
