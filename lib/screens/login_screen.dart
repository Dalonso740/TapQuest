import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void showMessage(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Message"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  // -----------------------------
  // LOGIN
  // -----------------------------
  Future<void> loginUser() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      showMessage("Enter username & password.");
      return;
    }

    final user = await DatabaseHelper.instance.validateLogin(username, password);

    if (user == null) {
      showMessage("Invalid username or password.");
      return;
    }

    // SAVE LOGIN SESSION
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("userId", user["id"]);

    Navigator.pushReplacementNamed(
      context,
      '/game',
      arguments: user["id"],
    );
  }

  // -----------------------------
  // CREATE ACCOUNT POPUP
  // -----------------------------
  void showCreateAccountPopup() {
    TextEditingController newUserCtrl = TextEditingController();
    TextEditingController newPassCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Create Account"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newUserCtrl,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: newPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final u = newUserCtrl.text.trim();
              final p = newPassCtrl.text.trim();

              if (u.isEmpty || p.isEmpty) {
                showMessage("Please fill out all fields.");
                return;
              }

              try {
                await DatabaseHelper.instance.insertUser({
                  "username": u,
                  "password": p,
                });

                Navigator.pop(context); // close popup
                showMessage("Account created! You can now log in.");

              } catch (e) {
                showMessage("Username already exists.");
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // LOGOUT FUNCTION (optional)
  // -----------------------------
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("userId");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const Icon(Icons.person, size: 90, color: Colors.deepPurpleAccent),
            const SizedBox(height: 25),

            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: "Username",
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Password",
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: loginUser,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text("Login", style: TextStyle(fontSize: 20)),
            ),

            TextButton(
              onPressed: showCreateAccountPopup,
              child: const Text("Create Account"),
            ),
          ],
        ),
      ),
    );
  }
}
