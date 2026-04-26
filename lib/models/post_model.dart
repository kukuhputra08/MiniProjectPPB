class PostModel {
  final int? id;
  final String title;
  final String category;
  final String positionNeeded;
  final int neededPlayers;
  final String location;
  final String eventDate;
  final String deadline;
  final String description;
  final String createdBy;
  final String ownerUid;
  final String? imagePath;
  final double? latitude;
  final double? longitude;

  PostModel({
    this.id,
    required this.title,
    required this.category,
    required this.positionNeeded,
    required this.neededPlayers,
    required this.location,
    required this.eventDate,
    required this.deadline,
    required this.description,
    required this.createdBy,
    required this.ownerUid,
    this.imagePath,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'position_needed': positionNeeded,
      'needed_players': neededPlayers,
      'location': location,
      'event_date': eventDate,
      'deadline': deadline,
      'description': description,
      'created_by': createdBy,
      'owner_uid': ownerUid,
      'image_path': imagePath,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'],
      title: map['title'],
      category: map['category'],
      positionNeeded: map['position_needed'],
      neededPlayers: map['needed_players'],
      location: map['location'],
      eventDate: map['event_date'],
      deadline: map['deadline'],
      description: map['description'],
      createdBy: map['created_by'],
      ownerUid: map['owner_uid'],
      imagePath: map['image_path'],
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
    );
  }
}