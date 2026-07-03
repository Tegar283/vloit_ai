import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'floating_chat_screen.dart';

import 'login_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => AppSetting(), child: const VloitAI()),
  );
}

@pragma('vm:entry-point')
void floatingMain() {
  runApp(const FloatingApp());
}

class FloatingApp extends StatelessWidget {
  const FloatingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: WidgetsBinding.instance.platformDispatcher.defaultRouteName,

      routes: {
        "/chat": (_) => const FloatingChatScreen(mode: "chat"),

        "/summary": (_) => const FloatingChatScreen(mode: "summary"),
      },
    );
  }
}

class VloitAI extends StatelessWidget {
  const VloitAI({super.key});

  @override
  Widget build(BuildContext context) {
    final setting = Provider.of<AppSetting>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "Vloit AI",

      theme: setting.darkMode
          ? ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: Colors.black,
              fontFamily: 'Poppins',
              colorScheme: const ColorScheme.dark(primary: Color(0xffffcc00)),
            )
          : ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: Colors.white,
              fontFamily: 'Poppins',
              colorScheme: const ColorScheme.light(primary: Color(0xffffcc00)),
            ),

      routes: {"/floating-chat": (_) => const FloatingChatScreen()},

      home: const LoginScreen(),
    );
  }
}

class AppSetting extends ChangeNotifier {
  bool darkMode = true;

  void changeTheme() {
    darkMode = !darkMode;

    notifyListeners();
  }

  void setTheme(bool value) {
    darkMode = value;

    notifyListeners();
  }

  String bahasa = "Indonesia";

  bool english = false;

  void changeLanguage(dynamic value) {
    if (value is String) {
      bahasa = value;

      english = value == "English";
    } else if (value is bool) {
      english = value;

      bahasa = value ? "English" : "Indonesia";
    }

    notifyListeners();
  }

  String text(String indo, String englishText) {
    return english ? englishText : indo;
  }

  String ukuran = "Sedang";

  double get textSize {
    if (ukuran == "Kecil") {
      return 14;
    }

    if (ukuran == "Besar") {
      return 22;
    }

    return 18;
  }

  void changeSize(String value) {
    ukuran = value;

    notifyListeners();
  }

  void changeTextSize(double value) {
    if (value <= 14) {
      ukuran = "Kecil";
    } else if (value >= 22) {
      ukuran = "Besar";
    } else {
      ukuran = "Sedang";
    }

    notifyListeners();
  }
}
