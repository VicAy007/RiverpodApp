import 'package:flutter/foundation.dart';

/// Profil utilisateur (mocké, conformément au cahier des charges).
@immutable
class UserProfile {
  final String fullName;
  final String email;
  final String avatarUrl;
  final String memberSince;
  final int totalOrders;

  const UserProfile({
    required this.fullName,
    required this.email,
    required this.avatarUrl,
    required this.memberSince,
    required this.totalOrders,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.fullName == fullName &&
          other.email == email &&
          other.avatarUrl == avatarUrl &&
          other.memberSince == memberSince &&
          other.totalOrders == totalOrders);

  @override
  int get hashCode => Object.hash(fullName, email, avatarUrl, memberSince, totalOrders);
}
