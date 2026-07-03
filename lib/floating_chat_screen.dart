import 'package:flutter/material.dart';
import 'services/native_service.dart';
import 'services/gemini_service.dart';

class FloatingChatScreen extends StatefulWidget {
  final String mode;

  const FloatingChatScreen({super.key, this.mode = "chat"});

  @override
  State<FloatingChatScreen> createState() => _FloatingChatScreenState();
}

class _FloatingChatScreenState extends State<FloatingChatScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<Map<String, String>> messages = [
    {"type": "ai", "text": "Halo, saya Vloit AI 👋"},
  ];

  bool get isSummary => widget.mode == "summary";

  bool loading = false;

  @override
  void initState() {
    super.initState();

    if (isSummary) {
      messages.clear();

      messages.add({
        "type": "ai",
        "text": "Silakan kirim teks yang ingin diringkas.",
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    if (controller.text.trim().isEmpty || loading) return;

    final text = controller.text.trim();

    controller.clear();

    setState(() {
      loading = true;

      // Yang tampil di chat
      messages.add({"type": "user", "text": text});
    });

    // Yang dikirim ke Gemini
    final request = List<Map<String, String>>.from(messages);

    if (isSummary) {
      request[request.length - 1] = {
        "type": "user",
        "text": "Ringkas teks berikut:\n\n$text",
      };
    }

    final answer = await GeminiService.askAI(request, "Indonesia");

    setState(() {
      messages.add({"type": "ai", "text": answer});

      loading = false;
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: Center(
        child: Container(
          width: 360,
          height: 600,

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(blurRadius: 15, color: Colors.black26)],
          ),

          child: Column(
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),

                decoration: const BoxDecoration(
                  color: Color(0xffffcc00),

                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(Icons.smart_toy),

                    const SizedBox(width: 10),

                    const Expanded(
                      child: Text(
                        "Vloit AI",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () async {
                        await NativeService.closeFloatingChat();
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              // CHAT
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(10),
                  itemCount: messages.length + (loading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (loading && index == messages.length) {
                      return const Padding(
                        padding: EdgeInsets.all(8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Vloit AI sedang mengetik..."),
                        ),
                      );
                    }

                    final msg = messages[index];
                    final isUser = msg["type"] == "user";

                    return Align(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,

                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),

                        constraints: const BoxConstraints(maxWidth: 260),

                        decoration: BoxDecoration(
                          color: isUser
                              ? const Color(0xffffcc00)
                              : Colors.grey.shade200,

                          borderRadius: BorderRadius.circular(15),
                        ),

                        child: Text(
                          msg["text"] ?? "",
                          style: TextStyle(
                            color: isUser ? Colors.black : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // INPUT
              Padding(
                padding: const EdgeInsets.all(10),

                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        onSubmitted: (_) => sendMessage(),

                        decoration: InputDecoration(
                          hintText: isSummary
                              ? "Masukkan teks..."
                              : "Tanyakan sesuatu...",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    IconButton(
                      onPressed: sendMessage,
                      icon: const Icon(Icons.send),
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
