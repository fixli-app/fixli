// lib/data/models/ad_model.dart

import 'package:equatable/equatable.dart';

class AdModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final String city;
  final String category; // ✅ NY
  final String? email;
  final String? phone;
  final String? website; // ✅ NY
  final String? ownerEmail; // ✅ NY: Ägarens e-post
  final String? logoPath; // ✅ NY: Logga
  final DateTime createdAt;
  final DateTime expiresAt;

  const AdModel({
    required this.id,
    required this.title,
    required this.body,
    required this.city,
    required this.category,
    this.email,
    this.phone,
    this.website,
    this.ownerEmail,
    this.logoPath,
    required this.createdAt,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [id, title, body, city, category, email, phone, website, ownerEmail, logoPath, createdAt, expiresAt];
}