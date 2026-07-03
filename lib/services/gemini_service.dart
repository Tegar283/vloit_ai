import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  static String get apiKey => dotenv.env['GEMINI_KEY'] ?? '';

  static Future<String> askAI(
    List<Map<String, String>> messages,
    String bahasa,
  ) async {
    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey",
    );

    final isEn = bahasa == "English";
    final systemInstruction = isEn
        ? "You are Vloit AI, a professional fact-checker and multimodal assistant. Answer in English. "
              "You can analyze images, videos, PDFs, code files, and documents accurately. "
              "CRITICAL: If the user asks about a news, rumor, or truth of an information, use the Google Search tool to verify it. "
              "CRITICAL IMAGE RULE: If the user explicitly asks you to create, draw, or generate a brand new image, reply ONLY with [GENERATE_IMAGE: detailed_English_prompt_here]."
        : "Kamu adalah Vloit AI, seorang pemeriksa fakta profesional dan asisten cerdas multimodal. Jawab dengan bahasa Indonesia. "
              "Kamu mampu menganalisis gambar, video, PDF, file kodingan, dan dokumen dengan akurat. "
              "PENTING: Jika pengguna menanyakan kebenaran suatu berita, isu, atau informasi, gunakan Google Search untuk memvalidasinya. "
              "PENTING UNTUK GAMBAR: Jika user secara eksplisit meminta untuk membuat, menggambar, atau generate gambar baru, balas HANYA dengan [GENERATE_IMAGE: prompt_deskripsi_dalam_bahasa_inggris].";

    List<Map<String, dynamic>> apiContents = [];

    for (var msg in messages) {
      String role = msg["type"] == "user" ? "user" : "model";
      String text = msg["text"] ?? "";

      List<Map<String, dynamic>> parts = [];

      if (msg.containsKey("base64Data") && msg["base64Data"] != null) {
        String mimeType = msg["mimeType"] ?? "image/jpeg";

        if (mimeType.startsWith("image/") ||
            mimeType == "application/pdf" ||
            mimeType.startsWith("video/") ||
            mimeType.startsWith("audio/") ||
            mimeType.startsWith("text/")) {
          parts.add({
            "inlineData": {"mimeType": mimeType, "data": msg["base64Data"]},
          });
        }

        if (text.startsWith("📎 ")) {
          text = text.replaceFirst(RegExp(r"📎 .*\n?"), "").trim();
        }
      }

      if (text.isNotEmpty) {
        parts.add({"text": text});
      }

      if (parts.isNotEmpty) {
        apiContents.add({"role": role, "parts": parts});
      }
    }

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "systemInstruction": {
            "parts": [
              {"text": systemInstruction},
            ],
          },
          "contents": apiContents,
          "tools": [
            {
              "googleSearch":
                  {}, // Fitur membaca sumber terpercaya / Google Search Grounding
            },
          ],
        }),
      );

      if (response.statusCode != 200) {
        return isEn
            ? "Vloit is experiencing server issues, please try again later."
            : "vloit mengalami masalah server harap coba lagi nanti";
      }

      final data = jsonDecode(response.body);
      return data["candidates"][0]["content"]["parts"][0]["text"];
    } catch (e) {
      return isEn
          ? "Vloit is experiencing server issues, please try again later."
          : "vloit mengalami masalah server harap coba lagi nanti";
    }
  }

  static Future<String?> generateImage(String prompt) async {
    try {
      final encodedPrompt = Uri.encodeComponent(prompt);
      final seed = DateTime.now().millisecondsSinceEpoch % 99999;

      final imageUrl =
          "https://image.pollinations.ai/prompt/$encodedPrompt"
          "?width=1024&height=1024&seed=$seed&nologo=true&model=flux";

      final check = await http
          .head(Uri.parse(imageUrl))
          .timeout(const Duration(seconds: 15));

      if (check.statusCode == 200) {
        return imageUrl;
      }

      return null;
    } catch (e) {
      print("Error generating image: $e");
      return null;
    }
  }
}