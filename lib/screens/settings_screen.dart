import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  static String selectedDifficulty = "medium";

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundOn = true;
  String difficulty = SettingsScreen.selectedDifficulty;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Settings")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // APPEARANCE
            Text("Appearance",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: Text("Dark Mode"),
              value: themeProvider.isDark,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),

            SizedBox(height: 25),

            // AUDIO
            Text("Audio",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SwitchListTile(
              title: Text("Sound FX"),
              value: soundOn,
              onChanged: (v) => setState(() => soundOn = v),
            ),

            SizedBox(height: 25),

            // DIFFICULTY
            Text("Difficulty",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              value: difficulty,
              items: ["easy", "medium", "hard"].map((level) {
                return DropdownMenuItem(
                    value: level, child: Text(level.toUpperCase()));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  difficulty = value!;
                });
              },
            ),

            Spacer(),

            Center(
              child: ElevatedButton(
                onPressed: () {
                  SettingsScreen.selectedDifficulty = difficulty;
                  Navigator.pop(context);
                },
                child: Text("Save Settings", style: TextStyle(fontSize: 20)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
