import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/typing_indicator.dart';
import 'edit_profile_screen.dart';

class ChatScreen extends StatefulWidget {
  final Chat chat;

  const ChatScreen({super.key, required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isRecording = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.sendMessage(
      widget.chat.id,
      _messageController.text.trim(),
      MessageType.text,
    );

    _messageController.clear();
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  Future<void> _pickImage() async {
    final XFile? image =
        await _imagePicker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final chatProvider =
          Provider.of<ChatProvider>(context, listen: false);
      chatProvider.sendMessage(
        widget.chat.id,
        image.path,
        MessageType.image,
      );

      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    }
  }

  void _toggleRecording() {
    setState(() => _isRecording = !_isRecording);

    if (!_isRecording) {
      final chatProvider =
          Provider.of<ChatProvider>(context, listen: false);
      chatProvider.sendMessage(
        widget.chat.id,
        'voice_message.m4a',
        MessageType.voice,
        audioDuration: 15,
      );

      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    }
  }

  void _simulateTyping() {
    final chatProvider =
        Provider.of<ChatProvider>(context, listen: false);

    chatProvider.setTyping(widget.chat.id, true);

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        chatProvider.setTyping(widget.chat.id, false);
      }
    });
  }

  String _formatTimestamp(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(time.year, time.month, time.day);

    final difference = today.difference(messageDate).inDays;

    if (difference == 0) {
      return 'TODAY AT ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } else if (difference == 1) {
      return 'YESTERDAY AT ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } else {
      final months = [
        'JAN','FEB','MAR','APR','MAY','JUN',
        'JUL','AUG','SEP','OCT','NOV','DEC'
      ];
      return '${time.day} ${months[time.month - 1]} AT ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  Widget _buildChatIntro() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          CircleAvatar(
            radius: 55,
            backgroundImage:
                NetworkImage(widget.chat.otherUser.avatarUrl),
          ),
          const SizedBox(height: 16),
          Text(
            widget.chat.otherUser.name,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.grey[300],
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text(
              "View Profile",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  color:
                      isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 14,
                ),
                children: const [
                  TextSpan(
                    text:
                        "🔒︎Messages and calls are secured with end-to-end encryption. "
                        "Only people in this chat can read, listen to or share them. ",
                  ),
                  TextSpan(
                    text: "Learn more",
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chat.otherUser.name),
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                final messages =
                    chatProvider.getMessages(widget.chat.id);
                final isTyping =
                    chatProvider.isTyping(widget.chat.id);

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount:
                      messages.length + 1 + (isTyping ? 1 : 0),
                  itemBuilder: (context, index) {

                    // Intro section
                    if (index == 0) {
                      return _buildChatIntro();
                    }

                    // Typing indicator
                    if (isTyping &&
                        index == messages.length + 1) {
                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundImage: NetworkImage(
                              widget.chat.otherUser.avatarUrl,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const TypingIndicator(),
                        ],
                      );
                    }

                    final message =
                        messages[index - 1];

                    final isMe =
                        message.senderId ==
                            chatProvider.currentUser.id;

                    bool showTimestamp = false;

                    if (index == 1) {
                      showTimestamp = true;
                    } else {
                      final prevMessage =
                          messages[index - 2];
                      final diff = message.timestamp
                          .difference(prevMessage.timestamp);
                      showTimestamp =
                          diff.inMinutes > 5;
                    }

                    return Column(
                      children: [
                        if (showTimestamp)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(
                                    vertical: 12),
                            child: Text(
                              _formatTimestamp(
                                  message.timestamp),
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[600],
                                fontWeight:
                                    FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        MessageBubble(
                          message: message,
                          isMe: isMe,
                          showAvatar: true,
                          avatarUrl:
                              widget.chat.otherUser.avatarUrl,
                          chatId: widget.chat.id,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          MessageInput(
            controller: _messageController,
            onSendMessage: _sendMessage,
            onPickImage: _pickImage,
            onToggleRecording: _toggleRecording,
            isRecording: _isRecording,
            onTyping: _simulateTyping,
          ),
        ],
      ),
    );
  }
}
