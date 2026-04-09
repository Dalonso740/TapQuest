import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> scores = [];

  @override
  void initState() {
    super.initState();
    loadScores();
  }

  Future<void> loadScores() async {
    final data = await DatabaseHelper.instance.getLeaderboard();
    setState(() => scores = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Leaderboard")),
      body: scores.isEmpty
          ? const Center(child: Text("No scores yet"))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: scores.length,
        itemBuilder: (context, index) {
          final s = scores[index];
          return Card(
            child: ListTile(
              title: Text("${index + 1}. ${s['username']}"),
              subtitle: Text(
                  "Score: ${s['score']} • Date: ${s['date']}"),
            ),
          );
        },
      ),
    );
  }
}