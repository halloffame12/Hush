import 'user.dart';

class ChatRoom {
  final String id;
  final String name;
  final String description;
  final List<User> users;
  final bool isPublic;
  final DateTime createdAt;

  ChatRoom({
    required this.id,
    required this.name,
    required this.description,
    required this.users,
    required this.isPublic,
    required this.createdAt,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      users: (json['users'] as List)
          .cast<Map<String, dynamic>>()
          .map(User.fromJson)
          .toList(),
      isPublic: json['isPublic'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'users': users.map((u) => u.toJson()).toList(),
      'isPublic': isPublic,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
