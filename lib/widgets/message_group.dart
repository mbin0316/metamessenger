import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/message.dart';
import 'message_bubble.dart';

class MessageGroup extends StatelessWidget {
  final List<Message> messages;
  final String currentUserId;
  final String avatarUrl;
  final String chatId;
  final bool showTimestamp;
  final DateTime? timestamp;

  const MessageGroup({
    super.key,
    required this.messages,
    required this.currentUserId,
    required this.avatarUrl,
    required this.chatId,
    this.showTimestamp = false,
    this.timestamp,
  });

  String _formatTimestamp(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);
    
    final difference = today.difference(messageDate).inDays;
    
    if (difference == 0) {
      // Today - show time
      return DateFormat('HH:mm').format(time);
    } else if (difference == 1) {
      // Yesterday
      return 'Yesterday, ${DateFormat('HH:mm').format(time)}';
    } else if (difference < 7) {
      // This week - show day name
      return '${DateFormat('EEEE').format(time)}, ${DateFormat('HH:mm').format(time)}';
    } else {
      // Older - show date
      return DateFormat('d MMM, HH:mm').format(time);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Timestamp separator (like "19 OCT AT 15:39" in screenshot)
        if (showTimestamp && timestamp != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              DateFormat('d MMM \'AT\' HH:mm').format(timestamp!).toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey[500] : Colors.grey[600],
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ),
        
        // Messages in this group
        ...messages.asMap().entries.map((entry) {
          final index = entry.key;
          final message = entry.value;
          final isMe = message.senderId == currentUserId;
          
          // Show avatar only on last message from other user
          final showAvatar = !isMe && 
              (index == messages.length - 1 || 
               messages[index + 1].senderId != message.senderId);

          return MessageBubble(
            message: message,
            isMe: isMe,
            showAvatar: showAvatar,
            avatarUrl: avatarUrl,
            chatId: chatId,
            showTimestamp: false, // We handle timestamps at group level
          );
        }).toList(),
      ],
    );
  }
}
