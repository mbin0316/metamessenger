import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/chat_provider.dart';
import 'edit_profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer2<ThemeProvider, ChatProvider>(
        builder: (context, themeProvider, chatProvider, child) {
          return ListView(
            children: [
              // Profile Section
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: chatProvider.currentUser.avatarUrl.startsWith('http')
                          ? NetworkImage(chatProvider.currentUser.avatarUrl)
                          : FileImage(File(chatProvider.currentUser.avatarUrl))
                              as ImageProvider,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      chatProvider.currentUser.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Active now',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Preferences Section
              _buildSectionHeader('Preferences'),
              
              SwitchListTile(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
                title: const Text('Dark Mode'),
                subtitle: const Text('Switch between light and dark theme'),
                secondary: Icon(
                  themeProvider.isDarkMode 
                      ? Icons.dark_mode 
                      : Icons.light_mode,
                ),
              ),

              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Notifications'),
                subtitle: const Text('Manage notification settings'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Privacy'),
                subtitle: const Text('Control your privacy settings'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              const Divider(),

              // Chat Settings Section
              _buildSectionHeader('Chat Settings'),

              ListTile(
                leading: const Icon(Icons.photo_outlined),
                title: const Text('Media & Files'),
                subtitle: const Text('Manage storage and auto-download'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.emoji_emotions_outlined),
                title: const Text('Message Reactions'),
                subtitle: const Text('Customize quick reactions'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: const Text('Chat Themes'),
                subtitle: const Text('Personalize your conversations'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              const Divider(),

              // About Section
              _buildSectionHeader('About'),

              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Help & Support'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Terms & Policies'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),

              const SizedBox(height: 20),

              // App Version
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
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }
}
