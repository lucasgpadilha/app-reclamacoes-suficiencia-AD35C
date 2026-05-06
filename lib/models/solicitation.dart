class Solicitation {
  final String id;
  final String title;
  final String description;
  final String? photoUrl;
  final double latitude;
  final double longitude;
  final String userId;
  final String userName;
  final DateTime createdAt;

  Solicitation({
    required this.id,
    required this.title,
    required this.description,
    this.photoUrl,
    required this.latitude,
    required this.longitude,
    required this.userId,
    required this.userName,
    required this.createdAt,
  });

  factory Solicitation.fromMap(Map<String, dynamic> map) {
    return Solicitation(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      photoUrl: map['photo_url'],
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      userId: map['user_id'],
      userName: map['user_name'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'photo_url': photoUrl,
      'latitude': latitude,
      'longitude': longitude,
      'user_id': userId,
      'user_name': userName,
    };
  }
}
