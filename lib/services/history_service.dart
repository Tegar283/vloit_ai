import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryService {
  static const String _key = 'history_data';

  static Future<List<Map<String, dynamic>>> getAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data == null) return [];
    try {
      return List<Map<String, dynamic>>.from(json.decode(data));
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveChatSession({
    required String sessionId,
    required String title,
    required String lastMessage,
    required List<Map<String, String>> fullMessages,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getAllHistory();

    int existingIndex = history.indexWhere(
      (item) => item['sessionId'] == sessionId,
    );

    Map<String, dynamic> sessionData = {
      'sessionId': sessionId,
      'question': title, 
      'answer': lastMessage, 
      'category': 'chat',
      'timestamp': DateTime.now().toIso8601String(),
      'messages':
          fullMessages,
    };

    if (existingIndex >= 0) {
      history[existingIndex] = sessionData;
    } else {
      history.insert(0, sessionData);
    }

    await prefs.setString(_key, json.encode(history));
  }

  static Future<void> saveChat(String question, String answer) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getAllHistory();

    history.insert(0, {
      'question': question,
      'answer': answer,
      'category': 'chat',
      'timestamp': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_key, json.encode(history));
  }

  static Future<void> saveSummary(String title, String summary) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getAllHistory();

    history.insert(0, {
      'question': title,
      'answer': summary,
      'category': 'ringkasan',
      'timestamp': DateTime.now().toIso8601String(),
      'messages': [
        {'type': 'user', 'text': title},
        {'type': 'ai', 'text': summary},
      ],
    });

    await prefs.setString(_key, json.encode(history));
  }

  static Future<int> getCountByCategory(String category) async {
    final history = await getAllHistory();
    return history.where((item) => item['category'] == category).length;
  }

  static Future<List<Map<String, dynamic>>> getHistory() async {
    return await getAllHistory();
  }
}
