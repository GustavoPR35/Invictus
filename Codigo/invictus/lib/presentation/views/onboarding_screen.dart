import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/onboarding_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final onboardingViewModel = Provider.of<OnboardingViewModel>(context);
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Diga-nos mais sobre você!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            Form(
              child: Column(
                children: [
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Nome Completo',
                    ),
                    onChanged: onboardingViewModel.setNomeCompleto,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Campo obrigatório'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Sua Idade'),
                    keyboardType: TextInputType.number,
                    onChanged: onboardingViewModel.setIdade,
                    validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 10
                        ? 'Idade inválida'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Principal Objetivo Fitness',
                    ),
                    onChanged: onboardingViewModel.setObjetivo,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Campo obrigatório'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onboardingViewModel.isLoading
                    ? null
                    : () async {
                        final success = await onboardingViewModel
                            .saveOnboardingData();
                        if (success) {
                          userViewModel.completeOnboarding();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Preencha o formulário corretamente.',
                              ),
                            ),
                          );
                        }
                      },
                child: onboardingViewModel.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Finalizar Configuração'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
