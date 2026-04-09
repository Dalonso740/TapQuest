import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Database
import 'db/database_helper.dart';

// Providers
import 'providers/theme_provider.dart';

// Screens
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/login_screen.dart';
import 'screens/game_screen.dart';
import 'screens/leaderboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SQLite database
  await DatabaseHelper.instance.database;

  // Check login state
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getInt("userId") != null;

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: TapQuestApp(isLoggedIn: isLoggedIn),
    ),
  );
}

class TapQuestApp extends StatelessWidget {
  final bool isLoggedIn;

  const TapQuestApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TapQuest',
      theme: ThemeData(
        brightness: themeProvider.isDark ? Brightness.dark : Brightness.light,
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Roboto',
      ),

      initialRoute: isLoggedIn ? '/game' : '/login',

      routes: {
        '/': (context) => HomeScreen(),
        '/settings': (context) => SettingsScreen(),
        '/login': (context) => LoginScreen(),
        '/game': (context) => GameScreen(),
        '/leaderboard': (context) => LeaderboardScreen(),
      },
    );
  }
}