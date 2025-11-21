import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tasksnap_app/screens/login_screen.dart';
import 'package:tasksnap_app/screens/navigation_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // MOSTRAR CARGA MIENTRAS ESPERA FIREBASE
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // SI YA HAY USUARIO, ENVIAR SOLO user.uid
        if (snapshot.hasData && snapshot.data != null) {
          final String uid = snapshot.data!.uid;

          return NavigationScreen(
            userId: uid,
          );
        }

        // SI NO ESTÁ LOGEADO, MOSTRAR LOGIN
        return const LoginScreen();
      },
    );
  }
}
