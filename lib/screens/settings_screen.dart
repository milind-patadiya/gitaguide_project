import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../language_provider.dart';
import 'privacy_policy_screen.dart';
import 'help_support_screen.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          settings.translate('settings'),
          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.orange),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            settings.translate('language'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 10,
            children: [
              _buildLanguageChip(context, "Hindi"),
              _buildLanguageChip(context, "English"),
              _buildLanguageChip(context, "Gujarati"),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            "App Settings",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text("Push Notifications"),
            subtitle: const Text("Daily shloka reminders"),
            value: settings.notificationsEnabled,
            activeThumbColor: Colors.orange,
            onChanged: (val) {
              settings.setNotificationsEnabled(val);
            },
          ),
          const Divider(),
          _buildSettingsTile(
            Icons.dark_mode,
            "Dark Mode",
            _getThemeModeName(settings.themeMode),
            () => _showThemeDialog(context, settings),
          ),
          _buildSettingsTile(
            Icons.font_download,
            "Text Size",
            _getFontSizeName(settings.fontSizeMultiplier),
            () => _showFontSizeDialog(context, settings),
          ),
          const SizedBox(height: 30),
          const Text(
            "Other",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          _buildSettingsTile(
            Icons.privacy_tip, 
            "Privacy Policy", 
            null, 
            () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()))
          ),
          _buildSettingsTile(
            Icons.help, 
            "Help & Support", 
            null, 
            () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpSupportScreen()))
          ),
          _buildSettingsTile(
            Icons.star, 
            "Rate the App", 
            null, 
            () => Share.share("Check out the GitaGuide App! https://play.google.com/store/apps/details?id=com.marwadiuniversity.gitaguide_project")
          ),
        ],
      ),
    );
  }

  String _getThemeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return "System Default";
      case ThemeMode.light:
        return "Light";
      case ThemeMode.dark:
        return "Dark";
    }
  }

  void _showThemeDialog(BuildContext context, LanguageProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Select Theme"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text("System Default"),
              value: ThemeMode.system,
              groupValue: settings.themeMode,
              activeColor: Colors.orange,
              onChanged: (val) {
                settings.setThemeMode(val!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text("Light"),
              value: ThemeMode.light,
              groupValue: settings.themeMode,
              activeColor: Colors.orange,
              onChanged: (val) {
                settings.setThemeMode(val!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text("Dark"),
              value: ThemeMode.dark,
              groupValue: settings.themeMode,
              activeColor: Colors.orange,
              onChanged: (val) {
                settings.setThemeMode(val!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getFontSizeName(double multiplier) {
    if (multiplier < 1.0) return "Small";
    if (multiplier > 1.0) return "Large";
    return "Medium";
  }

  void _showFontSizeDialog(BuildContext context, LanguageProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Select Text Size"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<double>(
              title: const Text("Small"),
              value: 0.8,
              groupValue: settings.fontSizeMultiplier,
              activeColor: Colors.orange,
              onChanged: (val) {
                settings.setFontSizeMultiplier(val!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<double>(
              title: const Text("Medium"),
              value: 1.0,
              groupValue: settings.fontSizeMultiplier,
              activeColor: Colors.orange,
              onChanged: (val) {
                settings.setFontSizeMultiplier(val!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<double>(
              title: const Text("Large"),
              value: 1.2,
              groupValue: settings.fontSizeMultiplier,
              activeColor: Colors.orange,
              onChanged: (val) {
                settings.setFontSizeMultiplier(val!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageChip(BuildContext context, String language) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    bool isSelected = languageProvider.currentLanguage == language;
    return ChoiceChip(
      label: Text(language),
      selected: isSelected,
      selectedColor: Colors.orange,
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
      onSelected: (selected) {
        if (selected) {
          languageProvider.changeLanguage(language);
        }
      },
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, String? trailingText, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) 
            Text(trailingText, style: const TextStyle(color: Colors.grey)),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }
}
