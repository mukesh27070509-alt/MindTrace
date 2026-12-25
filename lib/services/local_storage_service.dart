import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mindtrace/models/chat_message.dart';
import 'package:mindtrace/models/journal_entry.dart';
import 'package:mindtrace/models/mission_model.dart';
import 'package:mindtrace/models/skill_model.dart';
import 'package:mindtrace/models/user_profile.dart';

/// Local-first persistence repository built on SharedPreferences.
/// Designed behind clean methods so cloud sync with Supabase can be layered in.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _profileKey = 'mt_profile_v1';
  static const String _skillsKey = 'mt_skills_v1';
  static const String _journalKey = 'mt_journal_v1';
  static const String _historyKey = 'mt_mission_history_v1';
  static const String _chatKey = 'mt_chat_messages_v1';

  UserProfile? loadProfile() {
    final raw = _prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  List<SkillProfile>? loadSkills() {
    final raw = _prefs.getString(_skillsKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(SkillProfile.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSkills(List<SkillProfile> skills) async {
    final encoded = jsonEncode(skills.map((s) => s.toJson()).toList());
    await _prefs.setString(_skillsKey, encoded);
  }

  List<JournalEntry>? loadJournalEntries() {
    final raw = _prefs.getString(_journalKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(JournalEntry.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveJournalEntries(List<JournalEntry> entries) async {
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await _prefs.setString(_journalKey, encoded);
  }

  List<MissionCompletionRecord>? loadMissionHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(MissionCompletionRecord.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveMissionHistory(List<MissionCompletionRecord> history) async {
    final encoded = jsonEncode(history.map((h) => h.toJson()).toList());
    await _prefs.setString(_historyKey, encoded);
  }

  List<ChatMessage>? loadChatMessages() {
    final raw = _prefs.getString(_chatKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveChatMessages(List<ChatMessage> messages) async {
    final encoded = jsonEncode(messages.map((m) => m.toJson()).toList());
    await _prefs.setString(_chatKey, encoded);
  }

  Future<void> clearAll() async {
    await _prefs.remove(_profileKey);
    await _prefs.remove(_skillsKey);
    await _prefs.remove(_journalKey);
    await _prefs.remove(_historyKey);
    await _prefs.remove(_chatKey);
  }
}
