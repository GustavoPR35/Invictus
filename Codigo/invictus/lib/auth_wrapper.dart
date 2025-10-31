import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:invictus/app_lifecycle_manager.dart';
import 'package:invictus/presentation/views/loading_screen.dart';
import 'package:invictus/presentation/views/login_screen.dart';
import 'package:invictus/presentation/views/main_screen.dart';
import 'package:invictus/presentation/views/onboarding_screen_1.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    // ouvindo o estado de login do Firebase
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // esperando o Firebase checar o token
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          // enquanto carrega mostrar uma tela de login
          return const LoadingScreen();
        }
        // se encontrou um token entao o usuario esta logado
        if (authSnapshot.hasData) {
          final user = authSnapshot.data!;

          // verificando os dados do onboarding no banco
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('usuarios')
                .doc(user.uid)
                .get(),
            builder: (context, userDocSnapshot) {
              // esperando os dados do banco
              if (userDocSnapshot.connectionState == ConnectionState.waiting) {
                // enquanto esta buscando os dados mostra a tela de loading
                return const LoadingScreen();
              }

              if (userDocSnapshot.hasError || !userDocSnapshot.data!.exists) {
                // logado mas sem dado nenhum
                FirebaseAuth.instance.signOut();
                return const LoginScreen();
              }

              // se tiver os dados do usuário
              final data = userDocSnapshot.data!.data() as Map<String, dynamic>;
              final bool isOnboardingComplete =
                  data['onboardingComplete'] ?? false;

              if (isOnboardingComplete) {
                // logado e onboarding completo manda pra home
                return const AppLifecycleManager(child: MainScreen());
              } else {
                // logado mas falta onboarding
                return const AppLifecycleManager(child: OnboardingStep1());
              }
            },
          );
        }
        // usuario nao ta logado
        return const LoginScreen();
      },
    );
  }
}
