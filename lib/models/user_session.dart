class UserSession {
  final String userId;
  final String alias;
  final DateTime createdAt;
  final String? currentRoomId;

  UserSession({
    required this.userId,
    required this.alias,
    required this.createdAt,
    this.currentRoomId,
  });

  UserSession copyWith({
    String? userId,
    String? alias,
    DateTime? createdAt,
    String? currentRoomId,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      alias: alias ?? this.alias,
      createdAt: createdAt ?? this.createdAt,
      currentRoomId: currentRoomId ?? this.currentRoomId,
    );
  }

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      userId: json['userId'] as String,
      alias: json['alias'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      currentRoomId: json['currentRoomId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'alias': alias,
      'createdAt': createdAt.toIso8601String(),
      'currentRoomId': currentRoomId,
    };
  }
}
