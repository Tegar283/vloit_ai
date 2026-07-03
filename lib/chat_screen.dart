import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'services/gemini_service.dart';
import 'services/history_service.dart';
import 'services/native_service.dart';
import 'main.dart';

class ChatScreen extends StatefulWidget {
  final String? initialQuestion;
  final String? initialAnswer;
  final List<Map<String, String>>? initialMessages;
  final String? existingSessionId;

  const ChatScreen({
    super.key,
    this.initialQuestion,
    this.initialAnswer,
    this.initialMessages,
    this.existingSessionId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool hasText = false;
  bool loading = false;
  String? fileName;
  String? fileBase64;
  String? fileMimeType;
  String? textContent;
  String? sessionId;
  final Color yellow = const Color(0xffffcc00);

  late List<Map<String, String>> messages;
  late AnimationController _typingController;

  @override
  void initState() {
    super.initState();
    sessionId = widget.existingSessionId;

    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    NativeService.onImageCaptured.listen((base64) async {
      print("Screenshot diterima Flutter");

      final setting = Provider.of<AppSetting>(context, listen: false);

      setState(() {
        loading = true;

        messages.add({
          "type": "user",
          "text": "Jelaskan halaman ini",
          "base64Data": base64,
          "mimeType": "image/jpeg",
        });
      });

      _scrollToBottom();

      final answer = await GeminiService.askAI(messages, setting.bahasa);

      setState(() {
        messages.add({"type": "ai", "text": answer});

        loading = false;
      });

      _scrollToBottom();
    });

    if (widget.initialMessages != null) {
      messages = List<Map<String, String>>.from(widget.initialMessages!);
    } else if (widget.initialQuestion != null && widget.initialAnswer != null) {
      messages = [
        {"type": "user", "text": widget.initialQuestion!},
        {"type": "ai", "text": widget.initialAnswer!},
      ];
    } else {
      messages = [];
    }
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    _typingController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (messages.isEmpty) {
      final setting = Provider.of<AppSetting>(context, listen: false);
      final isEn = setting.bahasa == "English";
      messages.add({
        "type": "ai",
        "text": isEn
            ? "Hello I am Vloit AI.\nHow can I help you today?"
            : "Halo Saya Vloit AI.\nApa yang bisa saya bantu hari ini?",
      });
    }
  }

  Future<void> handleAttachment(String type) async {
    FilePickerResult? result;
    try {
      if (type == 'camera' || type == 'image') {
        result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          withData: true,
        );
      } else {
        result = await FilePicker.platform.pickFiles(
          type: FileType.any,
          allowMultiple: false,
          withData: true,
        );
      }

      if (result != null && result.files.first.bytes != null) {
        final file = result.files.first;
        final ext = file.name.toLowerCase();

        setState(() {
          fileName = file.name;
          fileBase64 = base64Encode(file.bytes!);
          fileMimeType = null;
          textContent = null;

          if (ext.endsWith('.png')) {
            fileMimeType = 'image/png';
          } else if (ext.endsWith('.webp')) {
            fileMimeType = 'image/webp';
          } else if (ext.endsWith('.jpg') || ext.endsWith('.jpeg')) {
            fileMimeType = 'image/jpeg';
          } else if (ext.endsWith('.gif')) {
            fileMimeType = 'image/gif';
          } else if (ext.endsWith('.pdf')) {
            fileMimeType = 'application/pdf';
          } else if (ext.endsWith('.doc') || ext.endsWith('.docx')) {
            fileMimeType = 'application/msword';
          } else if (ext.endsWith('.ppt') || ext.endsWith('.pptx')) {
            fileMimeType = 'application/vnd.ms-powerpoint';
          } else if (ext.endsWith('.xls') || ext.endsWith('.xlsx')) {
            fileMimeType = 'application/vnd.ms-excel';
          } else if (ext.endsWith('.csv')) {
            fileMimeType = 'text/csv';
          } else if (ext.endsWith('.mp4')) {
            fileMimeType = 'video/mp4';
          } else if (ext.endsWith('.avi')) {
            fileMimeType = 'video/avi';
          } else if (ext.endsWith('.mp3')) {
            fileMimeType = 'audio/mp3';
          } else if (ext.endsWith('.wav')) {
            fileMimeType = 'audio/wav';
          } else if (ext.endsWith('.txt') ||
              ext.endsWith('.dart') ||
              ext.endsWith('.json') ||
              ext.endsWith('.csv')) {
            fileMimeType = 'text/plain';
          } else {
            fileMimeType = 'application/octet-stream';
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memuat berkas: $e")));
    }
  }

  Future<void> sendMessage() async {
    String text = controller.text.trim();
    if (text.isEmpty && fileName == null) return;

    if (sessionId == null) {
      sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    }

    final setting = Provider.of<AppSetting>(context, listen: false);

    setState(() {
      Map<String, String> userMsg = {"type": "user"};
      if (fileName != null && fileBase64 != null) {
        userMsg["text"] = "📎 $fileName\n$text".trim();
        userMsg["base64Data"] = fileBase64!;
        userMsg["mimeType"] = fileMimeType ?? "image/jpeg";
      } else {
        userMsg["text"] = text;
      }
      messages.add(userMsg);
      loading = true;
      hasText = false;
    });

    controller.clear();
    setState(() {
      fileName = null;
      fileBase64 = null;
      fileMimeType = null;
      textContent = null;
    });

    _scrollToBottom();

    try {
      var answer = await GeminiService.askAI(messages, setting.bahasa);

      if (answer.contains("[GENERATE_IMAGE:")) {
        final regExp = RegExp(r"\[GENERATE_IMAGE:\s*(.*?)\]");
        final match = regExp.firstMatch(answer);
        if (match != null) {
          String imagePrompt = match.group(1)!;
          String? imageUrl = await GeminiService.generateImage(imagePrompt);

          setState(() {
            if (imageUrl != null) {
              messages.add({
                "type": "ai",
                "text": setting.bahasa == "English"
                    ? "Here is your image:"
                    : "Ini gambar hasil buatan saya:",
                "generatedImageUrl": imageUrl,
              });
            } else {
              messages.add({
                "type": "ai",
                "text": setting.bahasa == "English"
                    ? "Failed to generate image."
                    : "Gagal membuat gambar.",
              });
            }
            loading = false;
          });
          _scrollToBottom();
          return;
        }
      }

      setState(() {
        messages.add({"type": "ai", "text": answer});
        loading = false;
      });

      String firstQuestion = messages.firstWhere(
        (m) => m["type"] == "user",
        orElse: () => {"text": text.isNotEmpty ? text : "Percakapan Baru"},
      )["text"]!;

      await HistoryService.saveChatSession(
        sessionId: sessionId!,
        title: firstQuestion,
        lastMessage: answer,
        fullMessages: messages,
      );

      _scrollToBottom();
    } catch (e) {
      setState(() {
        messages.add({
          "type": "ai",
          "text": setting.bahasa == "English"
              ? "Vloit is experiencing server issues, please try again later."
              : "vloit mengalami masalah server harap coba lagi nanti",
        });
        loading = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _downloadImage(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final setting = Provider.of<AppSetting>(context);
    final isDark = setting.darkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff0a0a0a) : Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            // Logo Vloit Pada Bagian Top Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/vloit_bulat.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => CircleAvatar(
                  backgroundColor: yellow,
                  radius: 16,
                  child: const Text(
                    "V",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              "Vloit AI",
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              itemCount: messages.length + (loading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == messages.length) {
                  return _buildTypingIndicator(isDark);
                }
                return chatBubble(messages[index], isDark, setting);
              },
            ),
          ),
          _buildInputArea(isDark, setting),
        ],
      ),
    );
  }

  /// Memasukkan Gambar Logo Vloit Pada Sisi Kiri Animasi 3 Titik Loading
  Widget _buildTypingIndicator(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(
              14,
            ), // Dibuat sirkular/bulat penuh agar konsisten
            child: Image.asset(
              'assets/images/icon_vloit.png',
              width: 28,
              height: 28,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(width: 28, height: 28, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xff1a1a1a) : Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
                bottomRight: Radius.circular(14),
                bottomLeft: Radius.circular(0),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _typingController,
                  builder: (context, child) {
                    double value = _typingController.value * 3;
                    double opacity = (value - index).clamp(0.0, 1.0);
                    if (value > index + 1) {
                      opacity = (index + 2 - value).clamp(0.0, 1.0);
                    }
                    return Opacity(
                      opacity: opacity.clamp(0.2, 1.0),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white54 : Colors.black54,
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(bool isDark, AppSetting setting) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: isDark ? Colors.black : Colors.white,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (fileName != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: yellow.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.attach_file,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        fileName!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark ? Colors.amber : Colors.orange.shade800,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => setState(() {
                        fileName = null;
                        fileBase64 = null;
                      }),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.grey,
                  ),
                  onPressed: () => _showAttachmentBottomSheet(),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xff121212)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: controller,
                      maxLines: 4,
                      minLines: 1,
                      onChanged: (text) {
                        final isNotEmpty = text.trim().isNotEmpty;
                        if (hasText != isNotEmpty) {
                          setState(() {
                            hasText = isNotEmpty;
                          });
                        }
                      },
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: setting.bahasa == "English"
                            ? "Ask Vloit..."
                            : "Tanya Vloit...",
                        hintStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: (hasText || fileBase64 != null)
                      ? yellow
                      : Colors.grey.shade400,
                  radius: 22,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.black, size: 18),
                    onPressed: (hasText || fileBase64 != null) && !loading
                        ? sendMessage
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAttachmentBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Provider.of<AppSetting>(context, listen: false).darkMode
          ? const Color(0xff111111)
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildAttachOption(Icons.camera_alt, "Kamera", () {
                Navigator.pop(context);
                handleAttachment('camera');
              }),
              _buildAttachOption(Icons.image, "Galeri", () {
                Navigator.pop(context);
                handleAttachment('image');
              }),
              _buildAttachOption(Icons.file_present, "Berkas/Video", () {
                Navigator.pop(context);
                handleAttachment('file');
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttachOption(IconData icon, String label, VoidCallback onTap) {
    final isDark = Provider.of<AppSetting>(context, listen: false).darkMode;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: isDark
                ? Colors.grey.shade900
                : Colors.grey.shade100,
            child: Icon(icon, color: yellow),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  /// Memasukkan Gambar Logo Vloit Pada Sisi Kiri Bubble Balon Chat Milik AI
  Widget chatBubble(Map<String, String> msg, bool isDark, AppSetting setting) {
    bool user = msg["type"] == "user";
    bool hasUploadedFile = user && msg.containsKey("base64Data");
    bool isImage = hasUploadedFile && msg["mimeType"]!.startsWith("image/");
    bool hasGeneratedImage = !user && msg.containsKey("generatedImageUrl");
    String? generatedImageUrl = msg["generatedImageUrl"];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: user
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          // JIKA PESAN DARI AI: Tampilkan gambar aset profil berbentuk lingkaran disamping kiri balon teks
          if (!user) ...[
            Container(
              width:
                  32, // Sedikit disesuaikan ukurannya agar lebih pas dengan rasio balon teks
              height: 32,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/icon_vloit.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey.shade800,
                    child: const Center(
                      child: Text(
                        "V",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              decoration: BoxDecoration(
                color: user
                    ? yellow
                    : (isDark ? const Color(0xff1a1a1a) : Colors.white),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(14),
                  topRight: const Radius.circular(14),
                  bottomLeft: Radius.circular(user ? 14 : 0),
                  bottomRight: Radius.circular(user ? 0 : 14),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isImage) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(base64Decode(msg["base64Data"]!)),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if ((msg["text"] ?? "").isNotEmpty)
                    SelectableText(
                      msg["text"] ?? "",
                      style: TextStyle(
                        color: user
                            ? Colors.black
                            : (isDark ? Colors.white : Colors.black87),
                        fontSize: setting.textSize,
                        height: 1.4,
                      ),
                    ),
                  if (hasGeneratedImage && generatedImageUrl != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        generatedImageUrl,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 150,
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(
                              color: yellow,
                              strokeWidth: 2,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => _downloadImage(generatedImageUrl),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.download,
                              size: 16,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Unduh Gambar",
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
