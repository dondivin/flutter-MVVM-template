import 'package:equatable/equatable.dart';
import 'package:template_project/ui/common/utils/app_enums.dart';

class AppUser extends Equatable {
  final String id;
  final String email;
  final String? name;
  final String? photoUrl;
  final String? phoneNumber;
  final bool verified;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.email,
    this.name,
    this.photoUrl,
    this.phoneNumber,
    this.verified = false,
    this.role = UserRole.member,
  });

  static const empty = AppUser(id: '', email: '');

  bool get isEmpty => this == empty;
  bool get isNotEmpty => this != empty;
  bool get isAdmin => role == UserRole.admin || role == UserRole.devAdmin;

  factory AppUser.fromFirebase(Map<String, dynamic>? data) {
    final map = data ?? {};
    return AppUser(
      id: map['uid'] as String? ?? '',
      email: map['email'] as String? ?? '',
      name: map['name'] as String?,
      photoUrl: map['avatarUrl'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      verified: map['verified'] as bool? ?? false,
      role: _parseRole(map['role']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': id,
      'email': email,
      if (name != null) 'name': name,
      if (photoUrl != null) 'avatarUrl': photoUrl,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      'verified': verified,
      'role': role.name,
    };
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    String? phoneNumber,
    bool? verified,
    UserRole? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      verified: verified ?? this.verified,
      role: role ?? this.role,
    );
  }

  static UserRole _parseRole(dynamic value) {
    if (value is UserRole) return value;
    if (value is String) {
      return UserRole.values.firstWhere(
        (r) => r.name == value,
        orElse: () => UserRole.member,
      );
    }
    return UserRole.member;
  }

  @override
  List<Object?> get props =>
      [id, email, name, photoUrl, phoneNumber, verified, role];
}
