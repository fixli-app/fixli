import 'package:equatable/equatable.dart';
import 'package:fixli_app/data/datasources/app_database.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? location;
  final String? phone;
  final String? profilePicturePath;
  final String? bio;
  final bool isAdmin;
  // ✅ TILLAGD: Nytt fält
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.location,
    this.phone,
    this.profilePicturePath,
    this.bio,
    this.isAdmin = false,
    this.createdAt, // ✅ TILLAGD
  });

  factory UserModel.fromDrift(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      location: user.location,
      phone: user.phone,
      profilePicturePath: user.profilePicturePath,
      bio: user.bio,
      isAdmin: user.isAdmin,
      createdAt: user.createdAt, // ✅ TILLAGD
    );
  }

  // ✅ KIRURGISK TILLÄGG: För att läsa från Supabase
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      location: map['location'],
      phone: map['phone'],
      profilePicturePath: map['profile_picture_url'] ?? map['profile_picture_path'],
      bio: map['bio'],
      isAdmin: map['is_admin'] ?? false,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'].toString()) : null,
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? location,
    String? phone,
    String? profilePicturePath,
    String? bio,
    bool? isAdmin,
    DateTime? createdAt, // ✅ TILLAGD
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      profilePicturePath: profilePicturePath ?? this.profilePicturePath,
      bio: bio ?? this.bio,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt, // ✅ TILLAGD
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    location,
    phone,
    profilePicturePath,
    bio,
    isAdmin,
    createdAt, // ✅ TILLAGD
  ];
}