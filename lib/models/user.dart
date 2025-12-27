import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  final String id;
  final String email;
  @JsonKey(name: 'emailVerified')
  final bool emailVerified;
  final String? name;
  final String? image;
  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.emailVerified,
    this.name,
    this.image,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  /// Create User from Firestore document
  factory User.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return User(
      id: doc.id,
      email: data['email'] as String,
      emailVerified: data['emailVerified'] as bool? ?? false,
      name: data['name'] as String?,
      image: data['image'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert User to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'emailVerified': emailVerified,
      if (name != null) 'name': name,
      if (image != null) 'image': image,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
