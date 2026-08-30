import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_profile.dart';

/// PROVIDER 14 — userProfileProvider
/// Type   : Provider<UserProfile>
/// Rôle   : expose un profil utilisateur mocké, conformément au cahier des
///          charges. Centralise la donnée pour que l'écran Profil reste
///          un simple consommateur d'état.
/// Usage  : lu par l'écran Profil.
final userProfileProvider = Provider<UserProfile>((ref) {
  return const UserProfile(
    fullName: 'Alex Moreau',
    email: 'alex.moreau@example.com',
    avatarUrl: 'https://i.pravatar.cc/300?img=12',
    memberSince: 'Membre depuis 2023',
    totalOrders: 7,
  );
});
