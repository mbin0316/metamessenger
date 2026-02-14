enum MessageType {
  text,
  image,
  voice,
  video,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  seen,
}

class Message {
  final String id;
  final String senderId;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final MessageStatus status;
  final List<String> reactions;
  final String? replyToMessageId;
  final int? audioDuration; // For voice messages in seconds
  final bool isEdited; // Track if message was edited
  final DateTime? editedAt; // When it was last edited

  Message({
    required this.id,
    required this.senderId,
    required this.content,
    required this.type,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.reactions = const [],
    this.replyToMessageId,
    this.audioDuration,
    this.isEdited = false,
    this.editedAt,
  });

  Message copyWith({
    String? id,
    String? senderId,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    MessageStatus? status,
    List<String>? reactions,
    String? replyToMessageId,
    int? audioDuration,
    bool? isEdited,
    DateTime? editedAt,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      reactions: reactions ?? this.reactions,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      audioDuration: audioDuration ?? this.audioDuration,
      isEdited: isEdited ?? this.isEdited,
      editedAt: editedAt ?? this.editedAt,
    );
  }
}
