import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/translations.dart';

class SettingsScreen extends StatefulWidget {
  final String currentName;
  final Function(String) onUpdateName;

  const SettingsScreen({super.key, required this.currentName, required this.onUpdateName});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  bool notiEnabled = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myAppState = MyApp.of(context);
    final lang = myAppState?.language ?? 'th';
    final isDark = myAppState?.isDarkMode ?? false;
    
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final hintColor = isDark ? Colors.grey : Colors.black54;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F7),
      appBar: AppBar(
        title: Text(T.get('settings_title', lang), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(T.get('profile_info', lang), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: T.get('display_name_label', lang),
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF4A6B22)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity, height: 45,
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onUpdateName(_nameController.text.trim());
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(T.get('save_name_success', lang))));
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B22), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: Text(T.get('save_name_btn', lang), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(T.get('app_settings', lang), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(T.get('notifications_toggle', lang), style: TextStyle(fontSize: 14, color: textColor)),
                    activeThumbColor: const Color(0xFF4A6B22),
                    value: notiEnabled,
                    onChanged: (val) => setState(() => notiEnabled = val),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(T.get('dark_mode_toggle', lang), style: TextStyle(fontSize: 14, color: textColor)),
                    activeThumbColor: const Color(0xFF4A6B22),
                    value: isDark,
                    onChanged: (val) {
                      myAppState?.toggleDarkMode(val);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language, color: Color(0xFF4A6B22)),
                    title: Text(T.get('language_tile', lang), style: TextStyle(fontSize: 14, color: textColor)),
                    trailing: Text(
                      lang == 'th' ? T.get('lang_th', lang) : T.get('lang_en', lang), 
                      style: const TextStyle(color: Colors.grey, fontSize: 14)
                    ),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                        builder: (context) => Container(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(T.get('select_lang_title', lang), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                              const SizedBox(height: 16),
                              ListTile(
                                title: Text('ไทย (Thai)', style: TextStyle(color: textColor)),
                                trailing: lang == 'th' ? const Icon(Icons.check, color: Color(0xFF4A6B22)) : null,
                                onTap: () {
                                  myAppState?.setLanguage('th');
                                  Navigator.pop(context);
                                },
                              ),
                              const Divider(height: 1),
                              ListTile(
                                title: Text('English', style: TextStyle(color: textColor)),
                                trailing: lang == 'en' ? const Icon(Icons.check, color: Color(0xFF4A6B22)) : null,
                                onTap: () {
                                  myAppState?.setLanguage('en');
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}