import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import 'settings_screen.dart';

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int score = 0;
  int timeLeft = 45;
  double targetX = 100;
  double targetY = 300;
  double targetSize = 90;
  Timer? gameTimer;
  Timer? spawnTimer;
  Random random = Random();

  late int spawnSpeed;

  int? userId; // <<–– logged-in user ID

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Receive userId passed from LoginScreen
    userId = ModalRoute.of(context)!.settings.arguments as int?;
  }

  @override
  void initState() {
    super.initState();
    applyDifficulty();
    startGame();
  }

  void applyDifficulty() {
    switch (SettingsScreen.selectedDifficulty) {
      case "easy":
        spawnSpeed = 1200;
        break;
      case "medium":
        spawnSpeed = 800;
        break;
      case "hard":
        spawnSpeed = 500;
        break;
      default:
        spawnSpeed = 1000;
    }
  }

  void startGame() {
    score = 0;
    timeLeft = 45;
    targetSize = 90;

    // Game Timer
    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        timeLeft--;

        if (timeLeft == 30) targetSize = 65;
        if (timeLeft == 15) targetSize = 45;

        if (timeLeft <= 0) endGame();
      });
    });

    // Movement Timer
    spawnTimer = Timer.periodic(Duration(milliseconds: spawnSpeed), (timer) {
      moveTarget();
    });
  }

  void moveTarget() {
    final screen = MediaQuery.of(context).size;

    setState(() {
      targetX = random.nextDouble() * (screen.width - targetSize - 20);
      targetY = random.nextDouble() * (screen.height - targetSize - 150);
    });
  }

  void onTargetTapped() {
    setState(() => score++);
  }

  Future<void> saveScoreToDatabase() async {
    if (userId == null) return; // safety check
    await DatabaseHelper.instance.insertScore(userId!, score);
  }

  void endGame() async {
    gameTimer?.cancel();
    spawnTimer?.cancel();

    // Save score
    await saveScoreToDatabase();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Game Over"),
        content: Text("Your Score: $score"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              startGame();
            },
            child: const Text("Play Again"),
          ),
          TextButton(
            onPressed: () {
              Navigator.popUntil(context, ModalRoute.withName('/'));
            },
            child: const Text("Home"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    spawnTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TapQuest Game")),
      body: Stack(
        children: [
          Positioned(
            top: 20,
            left: 20,
            child:
            Text("Time Left: $timeLeft", style: const TextStyle(fontSize: 26)),
          ),
          Positioned(
            top: 60,
            left: 20,
            child: Text("Score: $score", style: const TextStyle(fontSize: 26)),
          ),
          Positioned(
            top: targetY,
            left: targetX,
            child: GestureDetector(
              onTap: onTargetTapped,
              child: Container(
                width: targetSize,
                height: targetSize,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}