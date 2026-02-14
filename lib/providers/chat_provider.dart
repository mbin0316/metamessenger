import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../services/database_service.dart';

class ChatProvider extends ChangeNotifier {
  final List<Chat> _chats = [];
  final Map<String, List<Message>> _messages = {};
  final Map<String, bool> _typingStatus = {};
  
  // Current user (you)
  User _currentUser = User(
    id: 'current_user',
    name: 'You',
    avatarUrl: 'https://i.pravatar.cc/150?img=1',
    isOnline: true,
  );

  User get currentUser => _currentUser;

  ChatProvider() {
    _loadFromDatabase();
  }

  List<Chat> get chats => _chats;
  
  List<Message> getMessages(String chatId) {
    return _messages[chatId] ?? [];
  }

  bool isTyping(String chatId) {
    return _typingStatus[chatId] ?? false;
  }

  // Load data from database
  Future<void> _loadFromDatabase() async {
    // Load current user
    final savedUser = DatabaseService.getCurrentUser();
    if (savedUser != null) {
      _currentUser = savedUser;
    } else {
      // Save default user
      await DatabaseService.saveCurrentUser(_currentUser);
    }

    // Load chats
    final savedChats = DatabaseService.getChats();
    if (savedChats.isNotEmpty) {
      _chats.clear();
      _chats.addAll(savedChats);
      
      // Load messages for each chat
      for (var chat in _chats) {
        final messages = DatabaseService.getMessages(chat.id);
        _messages[chat.id] = messages;
      }
      
      _sortChats();
    } else {
      // Initialize with sample data if database is empty
      await _initializeSampleData();
    }
    
    notifyListeners();
  }

  // Save data to database
  Future<void> _saveToDatabase() async {
    await DatabaseService.saveChats(_chats);
    
    for (var entry in _messages.entries) {
      await DatabaseService.saveMessages(entry.key, entry.value);
    }
  }

  void setTyping(String chatId, bool typing) {
    _typingStatus[chatId] = typing;
    // Update the chat's typing status
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex] = _chats[chatIndex].copyWith(isTyping: typing);
    }
    notifyListeners();
    // Don't save typing status to database - it's temporary
  }

  void sendMessage(String chatId, String content, MessageType type, {int? audioDuration}) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: currentUser.id,
      content: content,
      type: type,
      timestamp: DateTime.now(),
      status: MessageStatus.sent,
      audioDuration: audioDuration,
    );

    if (_messages[chatId] == null) {
      _messages[chatId] = [];
    }
    _messages[chatId]!.add(message);

    // Sort messages by timestamp
    _messages[chatId]!.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Update chat's last message
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex] = _chats[chatIndex].copyWith(
        lastMessage: message,
      );
      
      // Re-sort chats list
      _sortChats();
    }

    notifyListeners();
    
    // Save to database
    await DatabaseService.addMessage(chatId, message);
    await DatabaseService.updateChat(_chats[chatIndex]);
  }

  void markAsRead(String chatId) async {
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex] = _chats[chatIndex].copyWith(unreadCount: 0);
      notifyListeners();
      
      // Save to database
      await DatabaseService.updateChat(_chats[chatIndex]);
    }
  }

  // Update current user's profile picture
  void updateCurrentUserAvatar(String newAvatarUrl) async {
    _currentUser = _currentUser.copyWith(avatarUrl: newAvatarUrl);
    notifyListeners();
    
    // Save to database
    await DatabaseService.updateCurrentUser(_currentUser);
  }

  // Update current user's name
  void updateCurrentUserName(String newName) async {
    _currentUser = _currentUser.copyWith(name: newName);
    notifyListeners();
    
    // Save to database
    await DatabaseService.updateCurrentUser(_currentUser);
  }

  // Update other user's profile
  void updateUserProfile(String userId, {String? name, String? avatarUrl}) async {
    final chatIndex = _chats.indexWhere((c) => c.otherUser.id == userId);
    if (chatIndex != -1) {
      final updatedUser = _chats[chatIndex].otherUser.copyWith(
        name: name,
        avatarUrl: avatarUrl,
      );
      _chats[chatIndex] = _chats[chatIndex].copyWith(otherUser: updatedUser);
      notifyListeners();
      
      // Save to database
      await DatabaseService.updateChat(_chats[chatIndex]);
    }
  }

  // Update user profile picture (works for both current user and contacts)
  void updateUserProfilePicture(String userId, String newAvatarPath) async {
    if (userId == _currentUser.id) {
      // Update current user
      _currentUser = _currentUser.copyWith(avatarUrl: newAvatarPath);
      await DatabaseService.updateCurrentUser(_currentUser);
    } else {
      // Update contact
      final chatIndex = _chats.indexWhere((c) => c.otherUser.id == userId);
      if (chatIndex != -1) {
        final updatedUser = _chats[chatIndex].otherUser.copyWith(
          avatarUrl: newAvatarPath,
        );
        _chats[chatIndex] = _chats[chatIndex].copyWith(otherUser: updatedUser);
        await DatabaseService.updateChat(_chats[chatIndex]);
      }
    }
    notifyListeners();
  }

  // Edit an existing message
  void editMessage(String chatId, String messageId, String newContent, DateTime newTimestamp) async {
    if (_messages[chatId] == null) return;
    
    final messageIndex = _messages[chatId]!.indexWhere((m) => m.id == messageId);
    if (messageIndex != -1) {
      // Update the message
      _messages[chatId]![messageIndex] = _messages[chatId]![messageIndex].copyWith(
        content: newContent,
        timestamp: newTimestamp,
        isEdited: true,
        editedAt: DateTime.now(),
      );

      // Sort messages by timestamp (oldest to newest)
      _messages[chatId]!.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      // Update chat's last message (it's now the newest one)
      final chatIndex = _chats.indexWhere((c) => c.id == chatId);
      if (chatIndex != -1) {
        final lastMessage = _messages[chatId]!.isNotEmpty 
            ? _messages[chatId]!.last 
            : null;
        
        _chats[chatIndex] = _chats[chatIndex].copyWith(
          lastMessage: lastMessage,
        );

        // Re-sort chats list by last message time
        _sortChats();
        
        // Save to database
        await DatabaseService.updateMessage(chatId, _messages[chatId]![messageIndex]);
        await DatabaseService.updateChat(_chats[chatIndex]);
      }

      notifyListeners();
    }
  }

  // Helper method to sort chats
  void _sortChats() {
    _chats.sort((a, b) {
      // Pinned chats always at top
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      
      // Sort by last message time
      final aTime = a.lastMessage?.timestamp ?? DateTime(2000);
      final bTime = b.lastMessage?.timestamp ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });
  }

  // Delete a message
  void deleteMessage(String chatId, String messageId) async {
    if (_messages[chatId] == null) return;
    
    _messages[chatId]!.removeWhere((m) => m.id == messageId);

    // Update chat's last message
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      final lastMessage = _messages[chatId]!.isNotEmpty 
          ? _messages[chatId]!.last 
          : null;
      
      _chats[chatIndex] = _chats[chatIndex].copyWith(
        lastMessage: lastMessage,
      );

      // Re-sort chats list
      _sortChats();
      
      // Save to database
      await DatabaseService.deleteMessage(chatId, messageId);
      await DatabaseService.updateChat(_chats[chatIndex]);
    }

    notifyListeners();
  }

  Future<void> _initializeSampleData() async {
    // Sample users
    final users = [
      User(
        id: '1',
        name: 'Sarah Johnson',
        avatarUrl: 'https://i.pravatar.cc/150?img=5',
        isOnline: true,
        isActive: true,
      ),
      User(
        id: '2',
        name: 'Mike Chen',
        avatarUrl: 'https://i.pravatar.cc/150?img=12',
        isOnline: true,
        lastSeen: DateTime.now().subtract(const Duration(minutes: 5)),
        isActive: true,
      ),
      User(
        id: '3',
        name: 'Emily Davis',
        avatarUrl: 'https://i.pravatar.cc/150?img=9',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
        isActive: true,
      ),
      User(
        id: '4',
        name: 'James Wilson',
        avatarUrl: 'https://i.pravatar.cc/150?img=13',
        isOnline: true,
        isActive: false,
      ),
      User(
        id: '5',
        name: 'Lisa Anderson',
        avatarUrl: 'https://i.pravatar.cc/150?img=23',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(days: 1)),
        isActive: true,
      ),
      User(
        id: '6',
        name: 'David Brown',
        avatarUrl: 'https://i.pravatar.cc/150?img=33',
        isOnline: true,
        isActive: false,
      ),
      User(
        id: '7',
        name: 'Jessica Taylor',
        avatarUrl: 'https://i.pravatar.cc/150?img=28',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 12)),
        isActive: true,
      ),
      User(
        id: '8',
        name: 'Chris Martinez',
        avatarUrl: 'https://i.pravatar.cc/150?img=15',
        isOnline: true,
        isActive: false,
      ),
    ];

    // Create sample chats
    for (var i = 0; i < users.length; i++) {
      final chatId = 'chat_${users[i].id}';
      
      // Create sample messages for each chat
      final messages = [
        Message(
          id: '${i}_1',
          senderId: users[i].id,
          content: 'Hey! How are you?',
          type: MessageType.text,
          timestamp: DateTime.now().subtract(Duration(hours: i + 1)),
          status: MessageStatus.seen,
        ),
        Message(
          id: '${i}_2',
          senderId: currentUser.id,
          content: 'I\'m good, thanks! How about you?',
          type: MessageType.text,
          timestamp: DateTime.now().subtract(Duration(minutes: 50 - i * 5)),
          status: MessageStatus.seen,
        ),
        Message(
          id: '${i}_3',
          senderId: users[i].id,
          content: i.isEven 
              ? 'Great! Want to grab coffee later?' 
              : 'Doing well! Just finished a project.',
          type: MessageType.text,
          timestamp: DateTime.now().subtract(Duration(minutes: 30 - i * 3)),
          status: MessageStatus.delivered,
        ),
      ];

      _messages[chatId] = messages;

      _chats.add(
        Chat(
          id: chatId,
          otherUser: users[i],
          lastMessage: messages.last,
          unreadCount: i < 2 ? i + 1 : 0,
          isPinned: i == 0,
        ),
      );
    }

    // Sort chats by last message time
    _chats.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      
      final aTime = a.lastMessage?.timestamp ?? DateTime(2000);
      final bTime = b.lastMessage?.timestamp ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });
    
    // Save initial data to database
    await _saveToDatabase();
    await DatabaseService.saveCurrentUser(_currentUser);
  }
}
