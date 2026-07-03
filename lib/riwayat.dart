import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/history_service.dart';
import 'chat_screen.dart';
import 'main.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final Color yellow = const Color(0xffffcc00);
  List<Map<String, dynamic>> history = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await HistoryService.getAllHistory();
    setState(() {
      history = data;
      isLoading = false;
    });
  }

  void deleteItem(int index) async {
    setState(() {
      history.removeAt(index);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('history_data', json.encode(history));
  }

  void clearHistory() async {
    setState(() {
      history.clear();
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('history_data');
  }

  @override
  Widget build(BuildContext context) {
    final setting = Provider.of<AppSetting>(context);
    final isEn = setting.bahasa == "English";

    return Scaffold(
      backgroundColor: setting.darkMode ? Colors.black : Colors.white,
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: setting.darkMode
                  ? const [Color(0xff050505), Color(0xff111111)]
                  : const [Colors.white, Color(0xffeeeeee)],
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: yellow),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        isEn ? "History" : "Riwayat",
                        style: TextStyle(
                          color: setting.darkMode ? Colors.white : Colors.black,
                          fontSize: setting.textSize + 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_sweep, color: Colors.red),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(isEn ? "Clear All?" : "Hapus Semua?"),
                          content: Text(
                            isEn
                                ? "All chat history will be permanently deleted."
                                : "Semua riwayat chat akan dihapus permanen.",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(isEn ? "Cancel" : "Batal"),
                            ),
                            TextButton(
                              onPressed: () {
                                clearHistory();
                                Navigator.pop(context);
                              },
                              child: Text(
                                isEn ? "Delete" : "Hapus",
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 25),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (history.isEmpty)
                Center(
                  child: Text(
                    isEn ? "No history available" : "Belum ada riwayat",
                    style: TextStyle(
                      color: setting.darkMode ? Colors.white54 : Colors.black54,
                      fontSize: setting.textSize,
                    ),
                  ),
                )
              else
                ...history.asMap().entries.map((entry) {
                  int index = entry.key;
                  var item = entry.value;

                  DateTime dateTime = item["timestamp"] != null
                      ? DateTime.parse(item["timestamp"])
                      : DateTime.now();
                  String timeFormatted =
                      "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";

                  List<dynamic>? rawMsgs = item["messages"];
                  List<Map<String, String>>? parsedMsgs;

                  if (rawMsgs != null) {
                    parsedMsgs = rawMsgs.map((m) {
                      return Map<String, String>.from(
                        m.map(
                          (key, value) =>
                              MapEntry(key.toString(), value.toString()),
                        ),
                      );
                    }).toList();
                  }

                  return historyCard(
                    index,
                    item["question"] ??
                        (isEn ? "Chat Session" : "Sesi Percakapan"),
                    item["answer"] ?? "",
                    timeFormatted,
                    item["sessionId"],
                    parsedMsgs,
                    setting,
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget historyCard(
    int index,
    String title,
    String desc,
    String time,
    String? sId,
    List<Map<String, String>>? fullChat,
    AppSetting setting,
  ) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              initialQuestion: title,
              initialAnswer: desc,
              initialMessages: fullChat,
              existingSessionId: sId,
            ),
          ),
        );
        _loadHistory();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: setting.darkMode ? const Color(0xff111111) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: yellow.withOpacity(.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chat_bubble_outline, color: yellow),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: setting.darkMode ? Colors.white : Colors.black,
                      fontSize: setting.textSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: setting.darkMode ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  time,
                  style: TextStyle(
                    color: setting.darkMode ? Colors.white38 : Colors.black38,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => deleteItem(index),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
