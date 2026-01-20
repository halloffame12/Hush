class Message {
  final String id;
  final String senderId;
  final String senderAlias;
  final String content;
  final DateTime timestamp;
  final bool isOwn;

  Message({
    required this.id,
    required this.senderId,
    required this.senderAlias,
    required this.content,
    required this.timestamp,
    this.isOwn = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      senderAlias: json['senderAlias'] as String,
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isOwn: json['isOwn'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderAlias': senderAlias,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'isOwn': isOwn,
    };
  }
}
