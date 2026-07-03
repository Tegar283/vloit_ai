import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Tambah library ini
import 'services/history_service.dart';
import 'main.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final Color yellow = const Color(0xffffcc00);

  final TextEditingController nama = TextEditingController();

  int totalChat = 0;
  int totalRingkasan = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final chatCount = await HistoryService.getCountByCategory('chat');
    final summaryCount = await HistoryService.getCountByCategory('ringkasan');

    final prefs = await SharedPreferences.getInstance();

    setState(() {
      totalChat = chatCount;
      totalRingkasan = summaryCount;
      nama.text = prefs.getString('user_name') ?? "Pengguna";
      isLoading = false;
    });
  }

  Future<void> _saveProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', nama.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final setting = Provider.of<AppSetting>(context);
    final isEn = setting.bahasa == "English";

    return Scaffold(
      backgroundColor: setting.darkMode ? Colors.black : Colors.white,
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Container(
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
                    // HEADER BAR
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: yellow),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          isEn ? "Profile" : "Profil",
                          style: TextStyle(
                            color: setting.darkMode
                                ? Colors.white
                                : Colors.black,
                            fontSize: setting.textSize + 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // AVATAR & INFO UTAMA
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: yellow.withOpacity(0.2),
                            child: Icon(Icons.person, size: 50, color: yellow),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            nama.text,
                            style: TextStyle(
                              color: setting.darkMode
                                  ? Colors.white
                                  : Colors.black,
                              fontSize: setting.textSize + 4,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),

                    // STATISTIK KARTU
                    Row(
                      children: [
                        statCard(
                          totalChat.toString(),
                          isEn ? "Total Chat" : "Total Chat",
                          setting,
                        ),
                        statCard(
                          totalRingkasan.toString(),
                          isEn ? "Summaries" : "Ringkasan",
                          setting,
                        ),
                      ],
                    ),
                    const SizedBox(height: 35),

                    // EDIT FORM INPUTS
                    Text(
                      isEn ? "Personal Information" : "Informasi Pribadi",
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                        fontSize: setting.textSize + 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    input(isEn ? "Name" : "Nama", nama, setting),
                    const SizedBox(height: 25),

                    // BUTTON SIMPAN
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: yellow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () async {
                          await _saveProfileData(); // Jalankan fungsi simpan dahulu
                          setState(() {}); // Kemas kini UI nama di bawah avatar

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEn
                                      ? "Profile Updated!"
                                      : "Profil Berhasil Diperbarui!",
                                ),
                              ),
                            );
                          }
                        },
                        child: Text(
                          isEn ? "Save Changes" : "Simpan Perubahan",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget input(
    String label,
    TextEditingController controller,
    AppSetting setting,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        style: TextStyle(color: setting.darkMode ? Colors.white : Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: yellow),
          filled: true,
          fillColor: setting.darkMode
              ? const Color(0xff111111)
              : Colors.grey.shade200,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget statCard(String number, String text, AppSetting setting) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: setting.darkMode ? const Color(0xff111111) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: setting.darkMode ? Colors.white12 : Colors.black12,
          ),
        ),
        child: Column(
          children: [
            Text(
              number,
              style: TextStyle(
                color: yellow,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              text,
              style: TextStyle(
                color: setting.darkMode ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
