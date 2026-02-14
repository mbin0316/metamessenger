class User {
  final String id;
  final String name;
  final String avatarUrl;
  final bool isOnline;
  final DateTime? lastSeen;
  final bool isActive; // For Active status/Stories

  User({
    required this.id,
    required this.name,
    required this.avatarUrl,
    this.isOnline = false,
    this.lastSeen,
    this.isActive = false,
  });

  // Helper to get last seen text
  String getLastSeenText() {
    if (isOnline) return 'Active now';
    if (lastSeen == null) return 'Offline';
    
    final difference = DateTime.now().difference(lastSeen!);
    
    if (difference.inMinutes < 1) return 'Active just now';
    if (difference.inMinutes < 60) return 'Active ${difference.inMinutes}m ago';
    if (difference.inHours < 24) return 'Active ${difference.inHours}h ago';
    return 'Active ${difference.inDays}d ago';
  }

  // Create a copy with updated fields
  User copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    bool? isOnline,
    DateTime? lastSeen,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isActive: isActive ?? this.isActive,
    );
  }
}
