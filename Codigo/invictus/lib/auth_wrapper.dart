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
          if (userViewModel.user != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              userViewModel.clearUserData();
            });
          }
          return const LoginScreen();
        }
        // --- USUÁRIO LOGADO ---
        final firebaseUser = authSnapshot.data!;

        // Aqui precisamos "ouvir" o estado do ViewModel para saber se está carregando
        // Usamos Consumer para reconstruir SÓ esse pedaço se o UserViewModel mudar
        return Consumer<UserViewModel>(
          builder: (context, vm, child) {
            // Se o ViewModel não tem usuário ou é o errado -> Manda carregar
            if (vm.user == null || vm.user!.uid != firebaseUser.uid) {
              if (!vm.isLoading) {
                // Agendar o load para depois do build também!
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  vm.loadUserData();
                });
              }

              return const LoadingScreen();
            }

            // Tudo pronto
            if (vm.user!.onboardingComplete) {
              return const AppLifecycleManager(child: MainScreen());
            } else {
              return const AppLifecycleManager(child: OnboardingStep1());
            }
          },
        );
      },
    );
  }
}
