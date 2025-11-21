import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tasksnap_app/screens/edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String userId;

  const ProfileScreen({super.key, required this.userId});

  static const Color kDarkBrown = Color(0xFF5D4037);
  static const Color kBeigeBackground = Color(0xFFFFF9EB);
  static const Color kCardWhite = Colors.white;
  static const Color kGreenButton = Color(0xFF9BBA74);
  static const Color kCoffeeButton = Color(0xFFA1887F);
  static final BorderRadius kLargeBorderRadius = BorderRadius.circular(24);
  static final BorderRadius kPillBorderRadius = BorderRadius.circular(50);

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCardWhite,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: kDarkBrown),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            final currentEmail =
                FirebaseAuth.instance.currentUser?.email ?? '';

            return Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 50, bottom: 20),
                  color: kBeigeBackground,
                  child: const Text(
                    'Mi Perfil',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kDarkBrown,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Aún no completaste tu perfil.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditProfileScreen(
                                    userData: {
                                      'email': currentEmail,
                                      'username': '',
                                      'profilePhotoUrl': null,
                                    },
                                    userId: userId,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Completar perfil'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kGreenButton,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: kPillBorderRadius,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () => _signOut(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kCoffeeButton,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 24),
                              shape: RoundedRectangleBorder(
                                borderRadius: kPillBorderRadius,
                              ),
                            ),
                            child: const Text(
                              'Cerrar sesión',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          final Map<String, dynamic> userData =
              snapshot.data!.data() as Map<String, dynamic>;

          final String username = userData['username'] ?? 'Sin nombre';
          final String email = userData['email'] ?? 'Sin correo';
          final String? photoUrl = userData['profilePhotoUrl'];

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),

                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 65,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: photoUrl != null
                                ? NetworkImage(photoUrl)
                                : null,
                            child: photoUrl == null
                                ? const Icon(Icons.person,
                                    size: 60, color: Colors.grey)
                                : null,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        username,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: kDarkBrown,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Center(
                        child: SizedBox(
                          width: 160,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditProfileScreen(
                                    userData: userData,
                                    userId: userId,
                                  ),
                                ),
                              );

                              if (updated == true) {
                                (context as Element).reassemble();
                              }
                            },
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text('Editar perfil'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kGreenButton,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: kPillBorderRadius,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      _label('Nombre de usuario'),
                      _buildDisplayBox(username, Icons.person_outline),

                      const SizedBox(height: 25),

                      _label('Correo electrónico'),
                      _buildDisplayBox(email, Icons.email_outlined),

                      const SizedBox(height: 50),

                      ElevatedButton(
                        onPressed: () => _signOut(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kCoffeeButton,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          elevation: 3,
                          shadowColor: kCoffeeButton.withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: kPillBorderRadius,
                          ),
                        ),
                        child: const Text(
                          'Cerrar sesión',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0, left: 8.0),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: kDarkBrown,
          ),
        ),
      );

  Widget _buildDisplayBox(String text, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: kLargeBorderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: kDarkBrown.withOpacity(0.5), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, color: kDarkBrown),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
