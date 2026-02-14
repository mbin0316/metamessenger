import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/message.dart';
import '../models/chat.dart';

class DatabaseService {
  static const String _userBoxName = 'users';
  static const String _chatBoxName = 'chats';
  static const String _messageBoxName = 'messages';
  static const String _currentUserKey = 'current_user';

  // Initialize Hive database
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Open boxes
    await Hive.openBox(_userBoxName);
    await Hive.openBox(_chatBoxName);
    await Hive.openBox(_messageBoxName);
  }

  // Get boxes
  static Box get _userBox => Hive.box(_userBoxName);
  static Box get _chatBox => Hive.box(_chatBoxName);
  static Box get _messageBox => Hive.box(_messageBoxName);

  // ============ USER OPERATIONS ============
  
  // Save current user
  static Future<void> saveCurrentUser(User user) async {
    await _userBox.put(_currentUserKey, {
      'id': user.id,
      'name': user.name,
      'avatarUrl': user.avatarUrl,
      'isOnline': user.isOnline,
      'lastSeen': user.lastSeen?.toIso8601String(),
      'isActive': user.isActive,
    });
  }

  // Load current user
  static User? loadCurrentUser() {
    final data = _userBox.get(_currentUserKey);
    if (data == null) return null;

    return User(
      id: data['id'],
      name: data['name'],
      avatarUrl: data['avatarUrl'],
      isOnline: data['isOnline'] ?? false,
      lastSeen: data['lastSeen'] != null 
          ? DateTime.parse(data['lastSeen']) 
          : null,
      isActive: data['isActive'] ?? false,
    );
  }

  // ============ CHAT OPERATIONS ============
  
  // Save all chats
  static Future<void> saveChats(List<Chat> chats) async {
    final chatsData = chats.map((chat) => {
      'id': chat.id,
      'otherUserId': chat.otherUser.id,
      'otherUserName': chat.otherUser.name,
      'otherUserAvatarUrl': chat.otherUser.avatarUrl,
      'otherUserIsOnline': chat.otherUser.isOnline,
      'otherUserLastSeen': chat.otherUser.lastSeen?.toIso8601String(),
      'otherUserIsActive': chat.otherUser.isActive,
      'unreadCount': chat.unreadCount,
      'isPinned': chat.isPinned,
      'isMuted': chat.isMuted,
      'isTyping': chat.isTyping,
    }).toList();

    await _chatBox.put('all_chats', chatsData);
  }

  // Load all chats
  static List<Chat> loadChats() {
    final data = _chatBox.get('all_chats');
    if (data == null) return [];

    return (data as List).map((chatData) {
      final otherUser = User(
        id: chatData['otherUserId'],
        name: chatData['otherUserName'],
        avatarUrl: chatData['otherUserAvatarUrl'],
        isOnline: chatData['otherUserIsOnline'] ?? false,
        lastSeen: chatData['otherUserLastSeen'] != null
            ? DateTime.parse(chatData['otherUserLastSeen'])
            : null,
        isActive: chatData['otherUserIsActive'] ?? false,
      );

      return Chat(
        id: chatData['id'],
        otherUser: otherUser,
        lastMessage: null, // Will be set from messages
        unreadCount: chatData['unreadCount'] ?? 0,
        isPinned: chatData['isPinned'] ?? false,
        isMuted: chatData['isMuted'] ?? false,
        isTyping: chatData['isTyping'] ?? false,
      );
    }).toList();
  }

  // ============ MESSAGE OPERATIONS ============
  
  // Save messages for a chat
  static Future<void> saveMessages(String chatId, List<Message> messages) async {
    final messagesData = messages.map((msg) => {
      'id': msg.id,
      'senderId': msg.senderId,
      'content': msg.content,
      'type': msg.type.name,
      'timestamp': msg.timestamp.toIso8601String(),
      'status': msg.status.name,
      'reactions': msg.reactions,
      'replyToMessageId': msg.replyToMessageId,
      'audioDuration': msg.audioDuration,
      'isEdited': msg.isEdited,
      'editedAt': msg.editedAt?.toIso8601String(),
    }).toList();

    await _messageBox.put(chatId, messagesData);
  }

  // Load messages for a chat
  static List<Message> loadMessages(String chatId) {
    final data = _messageBox.get(chatId);
    if (data == null) return [];

    return (data as List).map((msgData) {
      return Message(
        id: msgData['id'],
        senderId: msgData['senderId'],
        content: msgData['content'],
        type: MessageType.values.firstWhere(
          (e) => e.name == msgData['type'],
          orElse: () => MessageType.text,
        ),
        timestamp: DateTime.parse(msgData['timestamp']),
        status: MessageStatus.values.firstWhere(
          (e) => e.name == msgData['status'],
          orElse: () => MessageStatus.sent,
        ),
        reactions: List<String>.from(msgData['reactions'] ?? []),
        replyToMessageId: msgData['replyToMessageId'],
        audioDuration: msgData['audioDuration'],
        isEdited: msgData['isEdited'] ?? false,
        editedAt: msgData['editedAt'] != null
            ? DateTime.parse(msgData['editedAt'])
            : null,
      );
    }).toList();
  }

  // ============ UTILITY ============
  
  // Clear all data (for testing)
  static Future<void> clearAllData() async {
    await _userBox.clear();
    await _chatBox.clear();
    await _messageBox.clear();
  }

  // Check if data exists
  static bool hasData() {
    return _userBox.isNotEmpty || 
           _chatBox.isNotEmpty || 
           _messageBox.isNotEmpty;
  }

  // ============ CONVENIENCE METHODS ============
  
  // Method aliases for ChatProvider compatibility
  static User? getCurrentUser() => loadCurrentUser();
  
  static Future<void> updateCurrentUser(User user) => saveCurrentUser(user);
  
  static List<Chat> getChats() => loadChats();
  
  static Future<void> updateChat(Chat chat) async {
    // Update single chat in the list
    final allChats = loadChats();
    final index = allChats.indexWhere((c) => c.id == chat.id);
    if (index != -1) {
      allChats[index] = chat;
    } else {
      allChats.add(chat);
    }
    await saveChats(allChats);
  }
  
  static Future<void> addMessage(String chatId, Message message) async {
    final messages = loadMessages(chatId);
    messages.add(message);
    await saveMessages(chatId, messages);
  }
  
  // Get messages for a chat (alias for loadMessages)
  static List<Message> getMessages(String chatId) => loadMessages(chatId);
  
  // Update an existing message
  static Future<void> updateMessage(String chatId, Message updatedMessage) async {
    final messages = loadMessages(chatId);
    final index = messages.indexWhere((m) => m.id == updatedMessage.id);
    if (index != -1) {
      messages[index] = updatedMessage;
      await saveMessages(chatId, messages);
    }
  }
  
  // Delete a message
  static Future<void> deleteMessage(String chatId, String messageId) async {
    final messages = loadMessages(chatId);
    messages.removeWhere((m) => m.id == messageId);
    await saveMessages(chatId, messages);
  }
  
  // Theme methods
  static Future<void> saveThemeMode(String mode) async {
    await _userBox.put('theme_mode', mode);
  }
  
  static String getThemeMode() {
    return _userBox.get('theme_mode', defaultValue: 'light');
  }
}

