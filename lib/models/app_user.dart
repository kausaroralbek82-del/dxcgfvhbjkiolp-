import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String photoUrl;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.photoUrl,
  });

  factory AppUser.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? {};
    return AppUser(
      id: data['id'] as String? ?? snapshot.id,
      name: data['name'] as String? ?? 'Guest Reader',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String? ?? '',
    );
  }
}
