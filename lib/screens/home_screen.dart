import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 30),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF673AB7), Color(0xFF311B92)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Icon(Icons.bolt, size: 95, color: Colors.amber),

            const SizedBox(height: 10),
            const Text(
              "TapQuest",
              style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 40),

            _menuButton(context, "Play Game", '/game'),
            _menuButton(context, "Leaderboard", '/leaderboard'),
            _menuButton(context, "Settings", '/settings'),
            _menuButton(context, "Login / Profile", '/login'),

            const SizedBox(height: 40),
            const Text("v1.0.0 • © 2025 TapQuest Team", style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _menuButton(BuildContext context, String text, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(text, style: const TextStyle(fontSize: 20)),
      ),
    );
  }
}
