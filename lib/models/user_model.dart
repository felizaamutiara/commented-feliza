
class UserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String image;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.image,
  });

  // Mengubah JSON dari API menjadi objek UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      image: json['image'] ?? '',
    );
  }

  // Mengubah objek menjadi JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'email': email,
      'image': image,
    };
  }

  // Menggabungkan nama depan dan belakang
  String get fullName => '$firstName $lastName'.trim();
}
