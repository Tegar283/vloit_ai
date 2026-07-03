import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/gemini_service.dart';
import '../services/history_service.dart';
import '../main.dart';

class RingkasanScreen extends StatefulWidget {
  const RingkasanScreen({super.key});

  @override
  State<RingkasanScreen> createState() => _RingkasanScreenState();
}

class _RingkasanScreenState extends State<RingkasanScreen> {
  final TextEditingController controller = TextEditingController();

  String hasil = "";
  bool loading = false;

  final Color yellow = const Color(0xffffcc00);

  Future<void> ringkas() async {
    final textInput = controller.text.trim();
    final setting = Provider.of<AppSetting>(context, listen: false);
    final isEn = setting.bahasa == "English";

    if (textInput.isEmpty) {
      setState(() {
        hasil = isEn
            ? "Please enter some text first."
            : "Masukkan teks terlebih dahulu.";
      });
      return;
    }

    setState(() {
      loading = true;
      hasil = "";
    });

    final prompt = isEn
        ? """
Summarize the following text into clear and easy-to-understand bullet points.

Text:
$textInput
"""
        : """
Ringkas teks berikut menjadi poin-poin penting yang mudah dipahami.

Teks:
$textInput
""";

    try {
      final answer = await GeminiService.askAI([
        {"type": "user", "text": prompt},
      ], setting.bahasa);

      String cuplikanTeks = textInput.length > 30
          ? "${textInput.substring(0, 30)}..."
          : textInput;

      String prefixTitle = isEn ? "Summary" : "Ringkasan";
      await HistoryService.saveSummary("$prefixTitle: $cuplikanTeks", answer);

      setState(() {
        hasil = answer;
        loading = false;
      });
    } catch (e) {
      setState(() {
        hasil = isEn ? "An error occurred.\n$e" : "Terjadi kesalahan.\n$e";
        loading = false;
      });
    }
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
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: yellow),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    isEn ? "Text Summary" : "Ringkas Teks",
                    style: TextStyle(
                      color: setting.darkMode ? Colors.white : Colors.black,
                      fontSize: setting.textSize + 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // INPUT TEXTFIELD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: setting.darkMode
                      ? const Color(0xff111111)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.description, color: yellow),
                        const SizedBox(width: 10),
                        Text(
                          isEn ? "Enter Text" : "Masukkan Teks",
                          style: TextStyle(
                            color: setting.darkMode
                                ? Colors.white
                                : Colors.black,
                            fontSize: setting.textSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: controller,
                      maxLines: 8,
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                        fontSize: setting.textSize,
                      ),
                      decoration: InputDecoration(
                        hintText: isEn
                            ? "Paste article or text here..."
                            : "Tempel artikel atau teks di sini...",
                        hintStyle: TextStyle(
                          color: setting.darkMode
                              ? Colors.white38
                              : Colors.black38,
                        ),
                        filled: true,
                        fillColor: setting.darkMode
                            ? const Color(0xff1a1a1a)
                            : Colors.grey.shade200,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // BUTTON PROSES
              GestureDetector(
                onTap: loading ? null : ringkas,
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: yellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: loading
                        ? const SizedBox(
                            height: 28,
                            width: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.black,
                            ),
                          )
                        : Text(
                            isEn ? "Summarize Now ✨" : "Ringkas Sekarang ✨",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: setting.textSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // HASIL RINGKASAN
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: setting.darkMode
                      ? const Color(0xff111111)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: yellow),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: yellow),
                        const SizedBox(width: 10),
                        Text(
                          isEn ? "Summary Result" : "Hasil Ringkasan",
                          style: TextStyle(
                            color: setting.darkMode
                                ? Colors.white
                                : Colors.black,
                            fontSize: setting.textSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    if (loading)
                      const Center(child: CircularProgressIndicator()),

                    if (!loading)
                      SelectableText(
                        hasil.isEmpty
                            ? (isEn
                                  ? "No summary yet..."
                                  : "Belum ada ringkasan...")
                            : hasil,
                        style: TextStyle(
                          color: setting.darkMode
                              ? Colors.white70
                              : Colors.black87,
                          fontSize: setting.textSize,
                          height: 1.5,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
