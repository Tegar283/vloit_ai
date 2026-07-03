import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_screen.dart';
import 'home_screen.dart';
import 'main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool rememberMe = false;
  bool isPasswordHidden = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedLoginData();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedLoginData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        rememberMe = prefs.getBool('remember_me') ?? false;
        if (rememberMe) {
          emailController.text = prefs.getString('saved_email') ?? '';
          passwordController.text = prefs.getString('saved_password') ?? '';
        }
      });
    } catch (e) {
      debugPrint("Error loading saved login data: $e");
    }
  }

  Future<void> _saveLoginData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remember_me', rememberMe);
    if (rememberMe) {
      await prefs.setString('saved_email', emailController.text.trim());
      await prefs.setString('saved_password', passwordController.text.trim());
    } else {
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
    }
  }

  void login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      final prefs = await SharedPreferences.getInstance();

      // Mengambil data kredensial yang tersimpan dari RegisterScreen
      String? registeredEmail = prefs.getString('registered_email');
      String? registeredPassword = prefs.getString('registered_password');

      String inputEmail = emailController.text.trim();
      String inputPassword = passwordController.text.trim();

      final setting = Provider.of<AppSetting>(context, listen: false);
      final isEn = setting.bahasa == "English";

      // 1. Cek apakah email terdaftar
      if (registeredEmail == null || registeredEmail != inputEmail) {
        setState(() {
          isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEn
                    ? "Email is not registered yet. Please register first!"
                    : "Email belum terdaftar. Silakan daftar terlebih dahulu!",
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (registeredPassword != inputPassword) {
        setState(() {
          isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isEn ? "Wrong password!" : "Password salah!"),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      await _saveLoginData();

      setState(() {
        isLoading = false;
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final setting = Provider.of<AppSetting>(context);
    final isEn = setting.bahasa == "English";
    final Color yellow = const Color(0xffFFD600);

    return Scaffold(
      backgroundColor: setting.darkMode ? Colors.black : Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: setting.darkMode
                ? const [Color(0xff0A0A0A), Color(0xff1A1A1A)]
                : const [Colors.white, Color(0xffeeeeee)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: 380,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: setting.darkMode
                    ? const Color(0xff121212)
                    : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: setting.darkMode ? Colors.white12 : Colors.black12,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      setting.darkMode ? 0.5 : 0.05,
                    ),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                if (setting.darkMode)
                                  BoxShadow(
                                    color: yellow.withOpacity(0.5),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                'assets/vloit_logo.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Vloit AI",
                            style: TextStyle(
                              color: yellow,
                              fontSize: setting.textSize + 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn ? "Welcome Back!" : "Selamat Datang Kembali!",
                            style: TextStyle(
                              color: setting.darkMode
                                  ? Colors.white70
                                  : Colors.black,
                              fontSize: setting.textSize,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),

                    Text(
                      "Email",
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: setting.textSize,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: emailController,
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: "example@gmail.com",
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: setting.darkMode
                            ? const Color(0xff1A1A1A)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: Colors.grey,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return isEn
                              ? "Please enter your email"
                              : "Email tidak boleh kosong";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    Text(
                      "Password",
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: setting.textSize,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: passwordController,
                      obscureText: isPasswordHidden,
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: "••••••••",
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: setting.darkMode
                            ? const Color(0xff1A1A1A)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Colors.grey,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordHidden
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordHidden = !isPasswordHidden;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return isEn
                              ? "Please enter your password"
                              : "Password tidak boleh kosong";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: rememberMe,
                              activeColor: yellow,
                              checkColor: Colors.black,
                              onChanged: (value) {
                                setState(() {
                                  rememberMe = value!;
                                });
                              },
                            ),
                            Text(
                              isEn ? "Remember Me" : "Ingat Saya",
                              style: TextStyle(
                                color: setting.darkMode
                                    ? Colors.white70
                                    : Colors.black,
                                fontSize: setting.textSize - 2,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            isEn ? "Forgot Password?" : "Lupa Password?",
                            style: TextStyle(
                              color: yellow,
                              fontSize: setting.textSize - 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: yellow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: isLoading ? null : login,
                        child: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.black,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                isEn ? "Login" : "Masuk",
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isEn
                              ? "Don't have an account? "
                              : "Belum punya akun? ",
                          style: TextStyle(
                            color: setting.darkMode
                                ? Colors.white70
                                : Colors.black,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: Text(
                            isEn ? "Register" : "Daftar",
                            style: TextStyle(
                              color: yellow,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
