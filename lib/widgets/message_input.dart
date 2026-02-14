import 'package:flutter/material.dart';

class MessageInput extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSendMessage;
  final VoidCallback onPickImage;
  final VoidCallback onToggleRecording;
  final VoidCallback onTyping;
  final bool isRecording;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSendMessage,
    required this.onPickImage,
    required this.onToggleRecording,
    required this.onTyping,
    required this.isRecording,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  bool _isComposing = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {
      _isComposing = widget.controller.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          // Plus button
          if (!_isComposing && !widget.isRecording)
            IconButton(
              onPressed: _showAttachmentOptions,
              icon: const Icon(Icons.add_circle),
              color: Theme.of(context).primaryColor,
              iconSize: 28,
            ),

          // Camera button
          if (!_isComposing && !widget.isRecording)
            IconButton(
              onPressed: () {
                // Open camera
              },
              icon: const Icon(Icons.camera_alt),
              color: Theme.of(context).primaryColor,
              iconSize: 24,
            ),

          // Image picker button
          if (!_isComposing && !widget.isRecording)
            IconButton(
              onPressed: widget.onPickImage,
              icon: const Icon(Icons.photo),
              color: Theme.of(context).primaryColor,
              iconSize: 24,
            ),

          // Recording indicator
          if (widget.isRecording)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('Recording...'),
                    const Spacer(),
                    const Text('0:00'),
                  ],
                ),
              ),
            )
          else
            // Text input
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: widget.controller,
                        onChanged: (text) {
                          if (text.isNotEmpty) {
                            widget.onTyping();
                          }
                        },
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        // Show emoji picker
                      },
                      icon: const Icon(Icons.emoji_emotions_outlined),
                      color: Theme.of(context).primaryColor,
                      iconSize: 24,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(width: 8),

          // Send or Voice button
          GestureDetector(
            onTap: _isComposing ? widget.onSendMessage : null,
            onLongPressStart: !_isComposing 
                ? (_) => widget.onToggleRecording() 
                : null,
            onLongPressEnd: widget.isRecording 
                ? (_) => widget.onToggleRecording() 
                : null,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isComposing
                    ? Icons.send
                    : widget.isRecording
                        ? Icons.stop
                        : Icons.mic,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentOptions() {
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
            _buildAttachmentOption(
              Icons.photo_library,
              'Photo & Video',
              Colors.purple,
              widget.onPickImage,
            ),
            _buildAttachmentOption(
              Icons.camera_alt,
              'Camera',
              Colors.red,
              () {
                Navigator.pop(context);
                // Open camera
              },
            ),
            _buildAttachmentOption(
              Icons.insert_drive_file,
              'Document',
              Colors.blue,
              () {
                Navigator.pop(context);
                // Open file picker
              },
            ),
            _buildAttachmentOption(
              Icons.location_on,
              'Location',
              Colors.green,
              () {
                Navigator.pop(context);
                // Share location
              },
            ),
            _buildAttachmentOption(
              Icons.person,
              'Contact',
              Colors.orange,
              () {
                Navigator.pop(context);
                // Share contact
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}
