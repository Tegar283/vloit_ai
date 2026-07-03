import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'profil.dart';
import 'chat_screen.dart';
import 'pengaturan.dart';
import 'ringkasan.dart';
import 'riwayat.dart';
import 'main.dart';
import 'services/overlay_permission.dart';
import 'services/history_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color yellow = const Color(0xffffcc00);
  List<Map<String, dynamic>> recentConversations = [];
  bool isLoadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadRecentHistory();

    checkOverlay();
  }

  Future<void> checkOverlay() async {
    final allowed = await OverlayPermission.checkPermission();

    if (!allowed) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Izin Diperlukan"),
          content: const Text(
            "Vloit AI memerlukan izin 'Tampil di atas aplikasi lain' agar Bubble AI dapat digunakan.",
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context);

                await OverlayPermission.requestPermission();
              },
              child: const Text("Izinkan"),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _loadRecentHistory() async {
    try {
      final data = await HistoryService.getAllHistory();
      setState(() {
        // Mengambil maksimal 3 percakapan terbaru untuk halaman Home
        recentConversations = data.take(3).toList();
        isLoadingHistory = false;
      });
    } catch (e) {
      setState(() {
        isLoadingHistory = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final setting = Provider.of<AppSetting>(context);
    final isEn = setting.bahasa == "English";

    return Scaffold(
      backgroundColor: setting.darkMode ? Colors.black : Colors.white,
      bottomNavigationBar: bottomNav(context, setting),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: setting.darkMode
                  ? const [Color(0xff050505), Color(0xff111111)]
                  : const [Colors.white, Color(0xffeeeeee)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // --- BAGIAN APP BAR (LOGO & PROFIL) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 42,
                        height: 42,
                        child: Image.asset(
                          'assets/vloit.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 42,
                              height: 42,
                              color: yellow,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Vloit AI",
                        style: TextStyle(
                          color: yellow,
                          fontSize: setting.textSize + 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfilScreen()),
                      );
                    },
                    child: const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xff151515),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // --- KATA SAMBUTAN ---
              Text(
                isEn ? "Hi, User 👋" : "Hai, Pengguna 👋",
                style: TextStyle(
                  color: setting.darkMode ? Colors.white : Colors.black,
                  fontSize: setting.textSize + 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isEn
                    ? "Is there anything Vloit can help you with today?"
                    : "Ada yang bisa Vloit bantu hari ini?",
                style: TextStyle(
                  color: setting.darkMode ? Colors.white54 : Colors.black54,
                  fontSize: setting.textSize,
                ),
              ),
              const SizedBox(height: 30),

              // --- BOX PENCARIAN / FITUR TANYA ---
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChatScreen()),
                  );
                  _loadRecentHistory(); // Refresh saat kembali dari chat
                },
                child: Container(
                  height: 150,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: setting.darkMode
                        ? const Color(0xff171717)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: setting.darkMode ? Colors.white12 : Colors.black12,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? "Ask anything..." : "Tanyakan apa saja...",
                        style: TextStyle(
                          color: setting.darkMode
                              ? Colors.white54
                              : Colors.black54,
                          fontSize: setting.textSize + 2,
                        ),
                      ),
                      const Spacer(),
                      // ... potongan kode di dalam home_screen.dart ...
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              smallIcon(
                                Icons.camera_alt,
                                context,
                                isEn ? "Camera" : "Kamera",
                              ),
                              smallIcon(
                                Icons.image,
                                context,
                                isEn ? "Photo" : "Foto",
                              ),
                              smallIcon(
                                Icons.insert_drive_file,
                                context,
                                isEn ? "File" : "Berkas",
                              ),
                            ],
                          ),

                          const CircleAvatar(
                            radius: 24,
                            backgroundColor: Color(0xff151515),
                            child: Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- SUGGESTION CHIPS ---
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  chip(context, isEn ? "Explain AI" : "Jelaskan AI"),
                  chip(context, isEn ? "Summarize Article" : "Ringkas Artikel"),
                  chip(context, isEn ? "Content Ideas" : "Ide Konten"),
                  chip(context, isEn ? "Learn" : "Belajar"),
                ],
              ),
              const SizedBox(height: 35),

              // --- BAGIAN GRID FITUR ---
              title(isEn ? "Features" : "Fitur", setting),
              const SizedBox(height: 15),
              Row(
                children: [
                  feature(
                    context,
                    Icons.smart_toy,
                    isEn ? "Ask AI" : "Tanya AI",
                    "Tanya AI",
                    setting,
                  ),
                  feature(
                    context,
                    Icons.description,
                    isEn ? "Summarize" : "Ringkas",
                    "Ringkas",
                    setting,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  feature(
                    context,
                    Icons.history,
                    isEn ? "History" : "Riwayat",
                    "Riwayat",
                    setting,
                  ),
                  feature(
                    context,
                    Icons.settings,
                    isEn ? "Settings" : "Pengaturan",
                    "Pengaturan",
                    setting,
                  ),
                ],
              ),
              const SizedBox(height: 35),

              // --- PERCAKAPAN TERBARU ---
              title(
                isEn ? "Recent Conversations" : "Percakapan Terbaru",
                setting,
              ),
              const SizedBox(height: 5),

              if (isLoadingHistory)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (recentConversations.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      isEn
                          ? "No recent conversations"
                          : "Belum ada percakapan terbaru",
                      style: TextStyle(
                        color: setting.darkMode
                            ? Colors.white54
                            : Colors.black54,
                        fontSize: setting.textSize,
                      ),
                    ),
                  ),
                )
              else
                ...recentConversations.map((item) {
                  List<dynamic>? rawMsgs = item["messages"];
                  List<Map<String, String>>? parsedMsgs;

                  if (rawMsgs != null) {
                    // FIX ERROR: Pemetaan aman dari _JsonMap ke Map<String, String>
                    parsedMsgs = rawMsgs.map((m) {
                      return Map<String, String>.from(
                        m.map(
                          (key, value) =>
                              MapEntry(key.toString(), value.toString()),
                        ),
                      );
                    }).toList();
                  }

                  return historyItemWidget(
                    context,
                    item["question"] ?? "",
                    item["answer"] ?? "",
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

  Widget historyItemWidget(
    BuildContext context,
    String titleText,
    String descText,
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
              initialQuestion: titleText,
              initialAnswer: descText,
              initialMessages: fullChat,
              existingSessionId: sId,
            ),
          ),
        );
        _loadRecentHistory();
      },
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: setting.darkMode ? const Color(0xff111111) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titleText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: setting.darkMode ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              descText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: setting.darkMode ? Colors.white54 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget feature(
    BuildContext context,
    IconData icon,
    String displayName,
    String routeKey,
    AppSetting setting,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () async {
          if (routeKey == "Tanya AI")
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChatScreen()),
            );
          if (routeKey == "Ringkas")
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RingkasanScreen()),
            );
          if (routeKey == "Riwayat")
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatScreen()),
            );
          if (routeKey == "Pengaturan")
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PengaturanScreen()),
            );
          _loadRecentHistory();
        },
        child: Container(
          height: 140,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            color: setting.darkMode ? const Color(0xff111111) : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: yellow, size: 40),
              const SizedBox(height: 10),
              Text(
                displayName,
                style: TextStyle(
                  color: setting.darkMode ? Colors.white : Colors.black,
                  fontSize: setting.textSize,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget chip(BuildContext context, String text) {
    final setting = Provider.of<AppSetting>(context, listen: false);
    final isEn = setting.bahasa == "English";

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              initialQuestion: text,
              initialAnswer: isEn
                  ? "Sure! Let's talk about '$text'."
                  : "Tentu! Mari kita bahas tentang '$text'.",
            ),
          ),
        );
        _loadRecentHistory();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xff151515),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white70)),
      ),
    );
  }

  Widget smallIcon(IconData icon, BuildContext context, String text) {
    final setting = Provider.of<AppSetting>(context, listen: false);

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(text)));
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: setting.darkMode ? Colors.white12 : Colors.black12,
          ),
        ),
        child: Icon(
          icon,
          color: setting.darkMode ? Colors.white : Colors.black87,
          size: 18,
        ),
      ),
    );
  }

  Widget title(String text, AppSetting setting) {
    return Text(
      text,
      style: TextStyle(
        color: setting.darkMode ? Colors.white : Colors.black,
        fontSize: setting.textSize + 4,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget bottomNav(BuildContext context, AppSetting setting) {
    final isEn = setting.bahasa == "English";
    return Container(
      height: 75,
      color: setting.darkMode ? const Color(0xff090909) : Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          nav(context, Icons.home, "Home", "Home"),
          nav(context, Icons.history, isEn ? "History" : "Riwayat", "Riwayat"),
          nav(
            context,
            Icons.settings,
            isEn ? "Settings" : "Pengaturan",
            "Pengaturan",
          ),
        ],
      ),
    );
  }

  Widget nav(
    BuildContext context,
    IconData icon,
    String label,
    String routeKey,
  ) {
    return GestureDetector(
      onTap: () async {
        if (routeKey == "Pengaturan")
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PengaturanScreen()),
          );
        if (routeKey == "Riwayat")
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RiwayatScreen()),
          );
        _loadRecentHistory();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: yellow),
          Text(label, style: TextStyle(color: yellow)),
        ],
      ),
    );
  }
}
