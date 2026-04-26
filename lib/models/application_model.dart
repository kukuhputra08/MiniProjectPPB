class ApplicationModel {
  final int? id;
  final int postId;
  final String fullName;
  final String whatsapp;
  final String mainPosition;
  final String experience;
  final String selfiePath;
  final String status;
  final String createdAt;

  ApplicationModel({
    this.id,
    required this.postId,
    required this.fullName,
    required this.whatsapp,
    required this.mainPosition,
    required this.experience,
    required this.selfiePath,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'post_id': postId,
      'full_name': fullName,
      'whatsapp': whatsapp,
      'main_position': mainPosition,
      'experience': experience,
      'selfie_path': selfiePath,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory ApplicationModel.fromMap(Map<String, dynamic> map) {
    return ApplicationModel(
      id: map['id'],
      postId: map['post_id'],
      fullName: map['full_name'],
      whatsapp: map['whatsapp'],
      mainPosition: map['main_position'],
      experience: map['experience'],
      selfiePath: map['selfie_path'],
      status: map['status'],
      createdAt: map['created_at'],
    );
  }
}