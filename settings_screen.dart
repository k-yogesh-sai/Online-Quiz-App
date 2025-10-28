import 'package:flutter/material.dart';
import 'user_store.dart';

class SettingsScreen extends StatefulWidget {
  final void Function(bool) toggleTheme;
  const SettingsScreen({super.key, required this.toggleTheme});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  String userName = '';
  String userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    final user = await UserStore.getUser();
    setState(() {
      userName = user['name'] ?? '';
      userEmail = user['email'] ?? '';
    });
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Privacy Policy"),
        content: const Text(
          "This app stores your data locally using SharedPreferences. "
          "No data is shared externally or collected remotely. "
          "Your quiz progress and profile information remain private on your device.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: "QuizMaster",
      applicationVersion: "1.0.0",
      applicationIcon: const Icon(Icons.quiz, size: 40),
      children: [
        const Text("QuizMaster is a student-friendly quiz app built for learning and fun."),
      ],
    );
  }

  void _showFeedbackDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Send Feedback"),
        content: const Text("We'd love to hear your thoughts! Email us at support@quizmaster.app"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
        ],
      ),
    );
  }

  void _clearQuizHistory() async {
    await UserStore.clearQuizHistory();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Quiz history cleared successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[200],
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: isDark ? Colors.black : Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F2027), Color(0xFF2C5364)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : "U",
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E3C72)),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(userName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(userEmail, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // App Settings
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("App Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                // Dark Mode Toggle
                _animatedToggle(
                  icon: Icons.color_lens,
                  label: "Dark Mode",
                  value: isDark,
                  onChanged: widget.toggleTheme,
                  activeColor: Colors.black,
                  inactiveColor: Colors.blue,
                ),
                const Divider(),

                // Notifications Toggle
                _animatedToggle(
                  icon: Icons.notifications,
                  label: "Notifications",
                  value: notificationsEnabled,
                  onChanged: (value) => setState(() => notificationsEnabled = value),
                  activeColor: Colors.green,
                  inactiveColor: Colors.grey,
                ),
                const Divider(),

                // Clear Quiz History
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Color(0xFF1E3C72)),
                  title: const Text("Clear Quiz History"),
                  onTap: _clearQuizHistory,
                ),
                const Divider(),

                // Privacy Policy
                ListTile(
                  leading: const Icon(Icons.privacy_tip, color: Color(0xFF1E3C72)),
                  title: const Text("Privacy Policy"),
                  onTap: _showPrivacyDialog,
                ),
                const Divider(),

                // About
                ListTile(
                  leading: const Icon(Icons.info, color: Color(0xFF1E3C72)),
                  title: const Text("About"),
                  onTap: _showAboutDialog,
                ),
                const Divider(),

                // Feedback
                ListTile(
                  leading: const Icon(Icons.feedback, color: Color(0xFF1E3C72)),
                  title: const Text("Send Feedback"),
                  onTap: _showFeedbackDialog,
                ),
                const SizedBox(height: 8),

                Center(
                  child: Text(
                    "App Version 1.0.0",
                    style: TextStyle(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _animatedToggle({
    required IconData icon,
    required String label,
    required bool value,
    required Function(bool) onChanged,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: value ? activeColor.withOpacity(0.1) : inactiveColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: value ? activeColor : inactiveColor),
                const SizedBox(width: 12),
                Text(label, style: TextStyle(fontSize: 16, color: value ? activeColor : inactiveColor)),
              ],
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: value
                  ? Icon(Icons.toggle_on, key: const ValueKey(1), size: 40, color: activeColor)
                  : Icon(Icons.toggle_off, key: const ValueKey(0), size: 40, color: inactiveColor),
            ),
          ],
        ),
      ),
    );
  }
}
