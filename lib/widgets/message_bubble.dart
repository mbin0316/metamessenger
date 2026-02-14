import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/message.dart';
import '../providers/chat_provider.dart';
import '../screens/edit_message_screen.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final bool showAvatar;
  final String avatarUrl;
  final String chatId;
  final bool showTimestamp;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.showAvatar,
    required this.avatarUrl,
    required this.chatId,
    this.showTimestamp = true, // Show by default for compatibility
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            if (showAvatar)
              CircleAvatar(
                radius: 14,
                backgroundImage: NetworkImage(avatarUrl),
              )
            else
              const SizedBox(width: 28),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: _buildMessageContent(context),
          ),
          if (isMe) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context) {
    switch (message.type) {
      case MessageType.text:
        return _buildTextMessage(context);
      case MessageType.image:
        return _buildImageMessage(context);
      case MessageType.voice:
        return _buildVoiceMessage(context);
      case MessageType.video:
        return _buildVideoMessage(context);
    }
  }

  Widget _buildTextMessage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Share/Forward icon for sent messages
        if (isMe) ...[
          GestureDetector(
            onTap: () {
              // Forward message action
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4),
              child: Icon(
                Icons.reply,
                size: 20,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
        // Message bubble
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onLongPress: () => _showMessageOptions(context),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.7,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isMe
                      ? const Color(0xFF0084FF)
                      : (isDark ? const Color(0xFF3E4042) : const Color(0xFFE4E6EB)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  message.content,
                  style: TextStyle(
                    fontSize: 15,
                    color: isMe
                        ? Colors.white
                        : (isDark ? Colors.white : Colors.black87),
                    height: 1.3,
                  ),
                ),
              ),
            ),
            // Reactions at bottom-right corner of bubble
            if (message.reactions.isNotEmpty)
              Positioned(
                right: -4,
                bottom: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF3E4042) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.reactions.join(' '),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageMessage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (isMe) ...[
          GestureDetector(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4),
              child: Icon(
                Icons.reply,
                size: 20,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onLongPress: () => _showMessageOptions(context),
              onTap: () {
                // Show full image
              },
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(
                        Icons.image,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Reactions at bottom-right corner
            if (message.reactions.isNotEmpty)
              Positioned(
                right: -4,
                bottom: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF3E4042) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.reactions.join(' '),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildVoiceMessage(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (isMe) ...[
          GestureDetector(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4),
              child: Icon(
                Icons.reply,
                size: 20,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onLongPress: () => _showMessageOptions(context),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.6,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isMe
                      ? const Color(0xFF0084FF)
                      : (isDark ? const Color(0xFF3E4042) : const Color(0xFFE4E6EB)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.play_arrow,
                      color: isMe
                          ? Colors.white
                          : (isDark ? Colors.white : Colors.black87),
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Waveform visualization (simplified)
                          Row(
                            children: List.generate(
                              20,
                              (index) => Container(
                                width: 2,
                                height: (index % 3 + 1) * 8.0,
                                margin: const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? Colors.white70
                                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '0:${message.audioDuration?.toString().padLeft(2, '0') ?? '00'}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isMe
                                  ? Colors.white70
                                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Reactions at bottom-right corner
            if (message.reactions.isNotEmpty)
              Positioned(
                right: -4,
                bottom: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF3E4042) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.reactions.join(' '),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildVideoMessage(BuildContext context) {
    return _buildImageMessage(context); // Similar to image for now
  }


  void _showMessageOptions(BuildContext context) {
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
            _buildOption(context, Icons.emoji_emotions_outlined, 'React'),
            _buildOption(context, Icons.reply, 'Reply'),
            if (message.type == MessageType.text)
              _buildOption(context, Icons.copy, 'Copy'),
            _buildOption(context, Icons.forward, 'Forward'),
            
            // Edit option - Now available for ALL messages (yours and theirs)
            if (message.type == MessageType.text)
              _buildOption(
                context,
                Icons.edit,
                isMe ? 'Edit' : 'Edit their message',
                onTap: () {
                  Navigator.pop(context);
                  _editMessage(context);
                },
              ),
            
            // Delete option - Now available for ALL messages (yours and theirs)
            _buildOption(
              context,
              Icons.delete_outline,
              isMe ? 'Delete' : 'Delete their message',
              color: Colors.red,
              onTap: () {
                Navigator.pop(context);
                _deleteMessage(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editMessage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditMessageScreen(
          message: message,
          onSave: (newContent, newTimestamp) {
            final chatProvider = Provider.of<ChatProvider>(
              context,
              listen: false,
            );
            chatProvider.editMessage(
              chatId,
              message.id,
              newContent,
              newTimestamp,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Message updated')),
            );
          },
        ),
      ),
    );
  }

  void _deleteMessage(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isMe ? 'Delete Your Message' : 'Delete Their Message'),
        content: Text(
          isMe 
            ? 'Are you sure you want to delete this message?'
            : 'Are you sure you want to delete this message from them?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final chatProvider = Provider.of<ChatProvider>(
                context,
                listen: false,
              );
              chatProvider.deleteMessage(chatId, message.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isMe ? 'Your message deleted' : 'Their message deleted'
                  ),
                  backgroundColor: const Color(0xFF0084FF),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    IconData icon,
    String label, {
    Color? color,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: TextStyle(color: color),
      ),
      onTap: onTap ??
          () {
            Navigator.pop(context);
            // Handle action
          },
    );
  }
}
