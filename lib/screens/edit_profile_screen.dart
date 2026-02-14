import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';

class EditProfileScreen extends StatefulWidget {
  final bool isCurrentUser; // true for editing your profile, false for other users
  final String? userId; // null for current user, userId for others

  const EditProfileScreen({
    super.key,
    this.isCurrentUser = true,
    this.userId,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedImagePath;
  String _currentAvatarUrl = '';
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    
    if (widget.isCurrentUser) {
      _nameController.text = chatProvider.currentUser.name;
      _currentAvatarUrl = chatProvider.currentUser.avatarUrl;
    } else if (widget.userId != null) {
      final chat = chatProvider.chats.firstWhere(
        (c) => c.otherUser.id == widget.userId,
        orElse: () => chatProvider.chats.first,
      );
      _nameController.text = chat.otherUser.name;
      _currentAvatarUrl = chat.otherUser.avatarUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
        _hasChanges = true;
      });
    }
  }

  Future<void> _pickImageFromCamera() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
        _hasChanges = true;
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromCamera();
              },
            ),
            if (_selectedImagePath != null || _currentAvatarUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Photo'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImagePath = null;
                    _currentAvatarUrl = '';
                    _hasChanges = true;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  void _saveChanges() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final newName = _nameController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    if (widget.isCurrentUser) {
      // Update current user
      if (newName != chatProvider.currentUser.name) {
        chatProvider.updateCurrentUserName(newName);
      }
      
      if (_selectedImagePath != null) {
        // In a real app, upload to server and get URL
        // For now, we'll use the local path
        chatProvider.updateCurrentUserAvatar(_selectedImagePath!);
      }
    } else if (widget.userId != null) {
      // Update other user
      chatProvider.updateUserProfile(
        widget.userId!,
        name: newName,
        avatarUrl: _selectedImagePath,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCurrentUser ? 'Edit Profile' : 'Edit Contact'),
        actions: [
          TextButton(
            onPressed: _hasChanges || _nameController.text.isNotEmpty
                ? _saveChanges
                : null,
            child: const Text(
              'Save',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile Picture Section
          Center(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[300],
                      image: _selectedImagePath != null
                          ? DecorationImage(
                              image: FileImage(File(_selectedImagePath!)),
                              fit: BoxFit.cover,
                            )
                          : _currentAvatarUrl.isNotEmpty
                              ? DecorationImage(
                                  image: _currentAvatarUrl.startsWith('http')
                                      ? NetworkImage(_currentAvatarUrl)
                                      : FileImage(File(_currentAvatarUrl))
                                          as ImageProvider,
                                  fit: BoxFit.cover,
                                )
                              : null,
                    ),
                    child: _selectedImagePath == null &&
                            _currentAvatarUrl.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 60,
                            color: Colors.grey,
                          )
                        : null,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: _showImageSourceDialog,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Name Field
          Text(
            'Name',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Enter name',
              filled: true,
              fillColor: isDark ? Colors.grey[900] : Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: (value) {
              setState(() {
                _hasChanges = true;
              });
            },
          ),

          const SizedBox(height: 24),

          // Info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.blue[900]!.withOpacity(0.2)
                  : Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? Colors.blue[700]!.withOpacity(0.3)
                    : Colors.blue[200]!,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.blue[700],
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.isCurrentUser
                        ? 'Your profile picture and name will be visible to people you message.'
                        : 'Changes are local and won\'t affect the actual contact.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.blue[200] : Colors.blue[900],
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (!widget.isCurrentUser) ...[
            const SizedBox(height: 40),
            Text(
              'Note: In a real app with backend',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '• Profile pictures would be uploaded to a server (Firebase Storage, AWS S3, etc.)\n'
              '• Changes would sync across devices\n'
              '• You could only edit your own profile\n'
              '• Contact info would come from their actual profile',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
