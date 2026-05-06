class Comment {
  final String id;
  final String solicitationId;
  final String userId;
  final String userName;
  final String text;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.solicitationId,
    required this.userId,
    required this.userName,
    required this.text,
    required this.createdAt,
  });

  factory Comment.fromMap(Map<String, dynamic> map) {
    return Comment(
      id: map['id'],
      solicitationId: map['solicitation_id'],
      userId: map['user_id'],
      userName: map['user_name'],
      text: map['text'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'solicitation_id': solicitationId,
      'user_id': userId,
      'user_name': userName,
      'text': text,
    };
  }
}
