import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/native_service.dart';
import 'profil.dart';
import 'main.dart';
import 'login_screen.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final Color yellow = const Color(0xffffcc00);

  // State lokal khusus untuk fitur On/Off Asisten Melayang
  bool isAssistantOn = false;

  Future<void> checkAssistantStatus() async {
    bool running = await NativeService.isBubbleRunning();

    setState(() {
      isAssistantOn = running;
    });
  }

  @override
  void initState() {
    super.initState();

    checkAssistantStatus();
  }

  @override
  Widget build(BuildContext context) {
    final setting = Provider.of<AppSetting>(context);
    final isEn = setting.bahasa == "English";

    return Scaffold(
      backgroundColor: setting.darkMode ? Colors.black : Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: yellow),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                Text(
                  isEn ? "Settings" : "Pengaturan",
                  style: TextStyle(
                    color: setting.darkMode ? Colors.white : Colors.black,
                    fontSize: setting.textSize + 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // Tampilan profil Vloit AI
            profile(setting),

            section(isEn ? "Preferences" : "Preferensi", setting),

            settingTile(
              Icons.palette,
              isEn ? "Theme" : "Tema",
              setting.darkMode
                  ? (isEn ? "Dark" : "Gelap")
                  : (isEn ? "Light" : "Terang"),
              Switch(
                value: setting.darkMode,
                activeColor: yellow,
                onChanged: (v) {
                  setting.changeTheme();
                },
              ),
              setting,
            ),

            settingTile(
              Icons.language,
              isEn ? "Language" : "Bahasa",
              setting.bahasa,
              null,
              setting,
              tap: () {
                showLanguage(context, setting);
              },
            ),

            settingTile(
              Icons.text_fields,
              isEn ? "Text Size" : "Ukuran Teks",
              setting.ukuran == "Kecil" && isEn
                  ? "Small"
                  : setting.ukuran == "Sedang" && isEn
                  ? "Medium"
                  : setting.ukuran == "Besar" && isEn
                  ? "Large"
                  : setting.ukuran,
              null,
              setting,
              tap: () {
                showSize(context, setting);
              },
            ),

            // FITUR BARU: UI Toggle On/Off untuk Asisten Melayang menggunakan State Lokal
            settingTile(
              Icons.assistant,
              isEn ? "Floating Assistant" : "Asisten Melayang",
              isAssistantOn
                  ? (isEn ? "Active" : "Aktif")
                  : (isEn ? "Inactive" : "Nonaktif"),
              Switch(
                value: isAssistantOn,
                activeColor: yellow,
                onChanged: (value) async {
                  setState(() {
                    isAssistantOn = value;
                  });

                  if (value) {
                    await NativeService.showBubble();
                  } else {
                    await NativeService.hideBubble();
                  }
                },
              ),
              setting,
            ),

            section(isEn ? "Account" : "Akun", setting),

            settingTile(
              Icons.person,
              isEn ? "My Profile" : "Profil Saya",
              isEn ? "Manage account data" : "Atur data akun",
              null,
              setting,
              tap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilScreen()),
                );
              },
            ),

            const SizedBox(height: 30),

            // Tombol logout
            GestureDetector(
              onTap: () {
                logout(context);
              },
              child: Container(
                height: 55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.red),
                ),
                child: const Center(
                  child: Text(
                    "Log Out",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget profile(AppSetting setting) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: setting.darkMode
            ? const Color(0xff111111)
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: Image.asset(
              'assets/vloit.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return CircleAvatar(
                  backgroundColor: yellow,
                  child: const Icon(Icons.blur_on, color: Colors.black),
                );
              },
            ),
          ),
          const SizedBox(width: 15),
          Text(
            "Vloit AI",
            style: TextStyle(
              color: setting.darkMode ? Colors.white : Colors.black,
              fontSize: setting.textSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget section(String text, AppSetting setting) {
    return Padding(
      padding: const EdgeInsets.only(top: 15, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          color: setting.darkMode ? Colors.white54 : Colors.black54,
          fontSize: setting.textSize,
        ),
      ),
    );
  }

  Widget settingTile(
    IconData icon,
    String title,
    String sub,
    Widget? trailing,
    AppSetting setting, {
    VoidCallback? tap,
  }) {
    return GestureDetector(
      onTap: tap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: setting.darkMode ? const Color(0xff111111) : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(icon, color: yellow),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: setting.darkMode ? Colors.white : Colors.black,
                      fontSize: setting.textSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    sub,
                    style: TextStyle(
                      color: setting.darkMode ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            trailing ?? Icon(Icons.arrow_forward_ios, color: yellow, size: 18),
          ],
        ),
      ),
    );
  }

  void showLanguage(BuildContext context, AppSetting setting) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(setting.bahasa == "English" ? "Language" : "Bahasa"),
        actions: [
          TextButton(
            onPressed: () {
              setting.changeLanguage("Indonesia");
              Navigator.pop(context);
            },
            child: const Text("Indonesia"),
          ),
          TextButton(
            onPressed: () {
              setting.changeLanguage("English");
              Navigator.pop(context);
            },
            child: const Text("English"),
          ),
        ],
      ),
    );
  }

  void showSize(BuildContext context, AppSetting setting) {
    final isEn = setting.bahasa == "English";
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEn ? "Text Size" : "Ukuran Teks"),
        actions: [
          size("Kecil", isEn ? "Small" : "Kecil", setting, context),
          size("Sedang", isEn ? "Medium" : "Sedang", setting, context),
          size("Besar", isEn ? "Large" : "Besar", setting, context),
        ],
      ),
    );
  }

  Widget size(
    String valueKey,
    String label,
    AppSetting setting,
    BuildContext context,
  ) {
    return TextButton(
      onPressed: () {
        setting.changeSize(valueKey);
        Navigator.pop(context);
      },
      child: Text(label),
    );
  }

  void logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }
}
