import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/chat_provider.dart';

class StoriesList extends StatefulWidget {
  const StoriesList({super.key});

  @override
  State<StoriesList> createState() => _StoriesListState();
}

class _StoriesListState extends State<StoriesList> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        final activeUsers = chatProvider.chats
            .where((chat) => chat.otherUser.isActive)
            .toList();

        return SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: activeUsers.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildCreateStory(chatProvider);
              }

              final chat = activeUsers[index - 1];
              return _buildStoryItem(
                name: chat.otherUser.name,
                avatarUrl: chat.otherUser.avatarUrl,
                isOnline: chat.otherUser.isOnline,
                userId: chat.otherUser.id,
                chatProvider: chatProvider,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCreateStory(ChatProvider chatProvider) {
    final user = chatProvider.currentUser;

    return GestureDetector(
      onTap: () =>
          _showUploadOptions(user.id, 'You', chatProvider),
      child: _storyContainer(
        avatarUrl: user.avatarUrl,
        label: 'Create story',
        isOnline: false,
        isCreate: true,
      ),
    );
  }

  Widget _buildStoryItem({
    required String name,
    required String avatarUrl,
    required bool isOnline,
    required String userId,
    required ChatProvider chatProvider,
  }) {
    return GestureDetector(
      onTap: () =>
          _showUploadOptions(userId, name, chatProvider),
      child: _storyContainer(
        avatarUrl: avatarUrl,
        label: name.split(' ').first,
        isOnline: isOnline,
      ),
    );
  }

  Widget _storyContainer({
    required String avatarUrl,
    required String label,
    required bool isOnline,
    bool isCreate = false,
  }) {
    final imageProvider = avatarUrl.startsWith('http')
        ? NetworkImage(avatarUrl)
        : FileImage(File(avatarUrl)) as ImageProvider;

    return Container(
      width: 85,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 74,
                height: 74,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isCreate
                      ? null
                      : const LinearGradient(
                          colors: [
                            Color(0xFF0084FF),
                            Color(0xFF00C6FF),
                            Color(0xFFB026FF),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                ),
                child: CircleAvatar(
                  radius: 32,
                  backgroundImage: imageProvider,
                ),
              ),

              // Online indicator
              if (isOnline)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 3,
                      ),
                    ),
                  ),
                ),

              // Add icon for create
              if (isCreate)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0084FF),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showUploadOptions(
    String userId,
    String name,
    ChatProvider chatProvider,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Upload photo for $name',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading:
                  const Icon(Icons.camera_alt, color: Color(0xFF0084FF)),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                await _pickAndUploadImage(
                    ImageSource.camera, userId, chatProvider);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: Color(0xFF0084FF)),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                await _pickAndUploadImage(
                    ImageSource.gallery, userId, chatProvider);
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(
    ImageSource source,
    String userId,
    ChatProvider chatProvider,
  ) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image == null) return;

      chatProvider.updateUserProfilePicture(userId, image.path);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile picture updated!'),
          backgroundColor: Color(0xFF0084FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
