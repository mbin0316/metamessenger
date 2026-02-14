import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/chat_provider.dart';
import 'settings_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: const Row(
            children: [
              Text(
                'Menu',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        // Menu items
        Expanded(
          child: ListView(
            children: [
              // Profile Section
              Consumer<ChatProvider>(
                builder: (context, chatProvider, child) {
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundImage: chatProvider.currentUser.avatarUrl.startsWith('http')
                          ? NetworkImage(chatProvider.currentUser.avatarUrl)
                          : const NetworkImage('https://i.pravatar.cc/150?img=1')
                              as ImageProvider,
                    ),
                    title: Text(
                      chatProvider.currentUser.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text('View your profile'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  );
                },
              ),

              const Divider(),

              // Preferences
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Preferences',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
              ),

              Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return SwitchListTile(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) {
                      themeProvider.toggleTheme();
                    },
                    title: const Text('Dark Mode'),
                    secondary: Icon(
                      themeProvider.isDarkMode
                          ? Icons.dark_mode
                          : Icons.light_mode,
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Notifications & sounds'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Privacy & safety'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              const Divider(),

              // Features
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Features',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
              ),

              ListTile(
                leading: const Icon(Icons.group_outlined),
                title: const Text('Community chats'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.shopping_bag_outlined),
                title: const Text('Marketplace'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.games_outlined),
                title: const Text('Message requests'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: const Text('Archive'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              const Divider(),

              // Support
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Support',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
              ),

              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Help & support'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              const SizedBox(height: 20),

              // Version
              Center(
                child: Text(
                  'Messenger Clone v1.0.0',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }
}
