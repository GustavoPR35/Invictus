import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:invictus/app_lifecycle_manager.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/loading_screen.dart';
import 'package:invictus/presentation/views/login_screen.dart';
import 'package:invictus/presentation/views/main_screen.dart';
import 'package:invictus/presentation/views/onboarding_screen_1.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    // ouvindo o estado de login do Firebase
    final userViewModel = context.read<UserViewModel>();
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // esperando o Firebase checar o token
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          // enquanto carrega mostrar uma tela de login
          return const LoadingScreen();
        }
        if (!authSnapshot.hasData) {
          userViewModel.clearUserData();
          return const LoginScreen();
        }
        final user = context.watch<UserViewModel>().user;
        final isLoading = context.watch<UserViewModel>().isLoading;
        if (user == null && !isLoading) {
          Future.microtask(() => userViewModel.loadUserData());
        }
        if (isLoading || user == null) {
          print(
            "!!!!!!!!!! (ViewModel) carregando dados do usuário !!!!!!!!!!!!!",
          );
          return const LoadingScreen();
        }
        print("!!!!!!!!!! (ViewModel) existe dado do usuario !!!!!!!!!!!!!");
        final bool isOnboardingComplete = user.onboardingComplete;
        if (isOnboardingComplete) {
          print(
            "!!!!!!!!!!!!!! (ViewModel) onboarding concluido !!!!!!!!!!!!!!!",
          );
          return const AppLifecycleManager(child: MainScreen());
        } else {
          print(
            "!!!!!!!!!!!!!! (ViewModel) onboarding necessario !!!!!!!!!!!!!!!",
          );
          return const AppLifecycleManager(child: OnboardingStep1());
        }
      },
    );
  }
}
