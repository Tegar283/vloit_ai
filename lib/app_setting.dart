import 'package:flutter/material.dart';

class AppSetting extends ChangeNotifier {
  bool darkMode = true;
  String bahasa = "Indonesia";
  String ukuran = "Sedang";

  String get sizeKey => ukuran;

  double get textSize {
    if (ukuran == "Kecil") {
      return 14;
    }
    if (ukuran == "Besar") {
      return 22;
    }
    return 18;
  }

  void toggleTheme() {
    darkMode = !darkMode;
    notifyListeners();
  }

  void changeTheme() {
    darkMode = !darkMode;
    notifyListeners();
  }

  void changeLanguage(String value) {
    bahasa = value;
    notifyListeners();
  }

  void changeSize(String value) {
    ukuran = value;
    notifyListeners();
  }
}
