import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool hidePassword = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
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
                            isEn ? "Create Account" : "Buat Akun",
                            style: TextStyle(
                              color: yellow,
                              fontSize: setting.textSize + 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? "Join Vloit AI today"
                                : "Bergabung dengan Vloit AI sekarang",
                            style: TextStyle(
                              color: setting.darkMode
                                  ? Colors.white70
                                  : Colors.black,
                              fontSize: setting.textSize - 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    Text(
                      isEn ? "Full Name" : "Nama Lengkap",
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: setting.textSize,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: nameController,
                      style: TextStyle(
                        color: setting.darkMode ? Colors.white : Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: isEn ? "Your Name" : "Nama Anda",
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
                          Icons.person_outline,
                          color: Colors.grey,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return isEn
                              ? "Please enter your name"
                              : "Nama tidak boleh kosong";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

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
                      obscureText: hidePassword,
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
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return isEn
                              ? "Password must be at least 6 characters"
                              : "Password minimal 6 karakter";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 35),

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
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setString(
                              'registered_email',
                              emailController.text.trim(),
                            );
                            await prefs.setString(
                              'registered_password',
                              passwordController.text.trim(),
                            );
                            await prefs.setString(
                              'registered_name',
                              nameController.text.trim(),
                            );

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEn
                                        ? "Registration Successful! Please login."
                                        : "Pendaftaran Berhasil! Silakan login.",
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              Navigator.pop(context);
                            }
                          }
                        },
                        child: Text(
                          isEn ? "Register" : "Daftar",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isEn
                              ? "Already have an account? "
                              : "Sudah punya akun? ",
                          style: TextStyle(
                            color: setting.darkMode
                                ? Colors.white70
                                : Colors.black,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            isEn ? "Login" : "Masuk",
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
