import 'package:flutter/material.dart';
import 'homepage.dart';
import 'package:pill_reminder/auth/auth_service.dart';
import 'main_shell.dart';
import '../services/medication_service.dart';
import '../data/app_store.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Welcome Back",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF24E1F8),
                shadows: [
                  Shadow(
                    blurRadius: 18,
                    color: const Color(0xFF24E1F8).withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),

            _inputField(
              controller: emailController,
              hint: "Email",
              icon: Icons.email,
            ),

            const SizedBox(height: 20),

            _inputField(
              controller: passwordController,
              hint: "Password",
              icon: Icons.lock,
              isPassword: true,
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF24E1F8),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () async {
                  final email = emailController.text.trim();
                  final password = passwordController.text.trim();

                  if (email.isEmpty || password.isEmpty) {
                    _showError("Please fill all fields");
                    return;
                  }

                  try {
                    // 🔹 LOGIN
                    await AuthService()
                        .signInWithEmailPassword(email, password);

                    if (!mounted) return;

                    // 🔹 CLEAR OLD LOCAL DATA
                    AppStore.instance.clear();

                    // 🔹 FETCH FROM SUPABASE
                    final meds =
                        await MedicationService().fetchMedications();

                    // 🔹 LOAD INTO LOCAL STORE
                    for (final m in meds) {
                      AppStore.instance.addMedication(m);
                    }

                    // 🔹 GO TO MAIN APP
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MainShell(),
                      ),
                      (route) => false,
                    );
                  } catch (e) {
                    final msg = e.toString().toLowerCase();
                    if (msg.contains('email not confirmed')) {
                      _showError(
                          "Please verify your email first. Check inbox/spam.");
                    } else if (msg
                        .contains('invalid login credentials')) {
                      _showError("Incorrect email or password.");
                    } else {
                      _showError(e.toString());
                    }
                  }
                },
                child: const Text(
                  "Sign In",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Back",
                style: TextStyle(
                  color: Color(0xFF24E1F8),
                  fontSize: 16,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2F36)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white70),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
