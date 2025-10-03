import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/login_screen.dart';
import 'package:invictus/presentation/views/main_screen.dart';
import 'package:invictus/presentation/views/onboarding_screen_1.dart';
import 'package:provider/provider.dart';

final ValueNotifier<bool> isAuthenticated = ValueNotifier(false);

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    // A Lógica de 3 Vias:
    if (!userViewModel.isLoggedIn) {
      // 1. USUÁRIO NÃO LOGADO
      return const LoginScreen();
    }

    if (!userViewModel.isOnboardingCompleted) {
      // 2. LOGADO, MAS PRECISA DE ONBOARDING (Regra temporária)
      return const RegisterScreenStep2();
    }

    // 3. LOGADO E COM ONBOARDING COMPLETO (Após clicar em Finalizar)
    return const MainScreen();
  }
}
