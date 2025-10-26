import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/onboarding_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/widgets/day_selector.dart';
import 'package:invictus/presentation/widgets/radiocard_selector.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/widgets/progress/custom_progress_bar.dart';

class OnboardingScreen2 extends StatefulWidget {
  const OnboardingScreen2({super.key});

  @override
  State<OnboardingScreen2> createState() => _OnboardingScreen2State();
}

class _OnboardingScreen2State extends State<OnboardingScreen2> {
  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Erro no Cadastro"),
        content: Text(message),
        actions: <Widget>[
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fechar"),
          ),
        ],
      ),
    );
  }

  void _handleDaySelected(String dayValue) {
    setState(() {
      if (_selectedDays.contains(dayValue)) {
        _selectedDays.remove(dayValue);
      } else {
        _selectedDays.add(dayValue);
      }
      _selectedDaysHasError = false;
    });
  }

  final List<Map<String, String>> daysOfWeek = [
    {'label': 'D', 'value': 'DOM'},
    {'label': 'S', 'value': 'SEG'},
    {'label': 'T', 'value': 'TER'},
    {'label': 'Q', 'value': 'QUA'},
    {'label': 'Q', 'value': 'QUI'},
    {'label': 'S', 'value': 'SEX'},
    {'label': 'S', 'value': 'SAB'},
  ];

  Set<String> _selectedDays = {};
  String? _atividadeFavorita;

  final int step = 2;
  final int totalSteps = 2;
  final double progressValue = 0.99; // 99%

  bool _selectedDaysHasError = false;
  bool _atividadeFavoritaHasError = false;

  @override
  Widget build(BuildContext context) {
    final String stepText = 'Passo $step de $totalSteps';
    final String percentText = '${(progressValue * 100).round()}%';
    final primaryColor = Theme.of(context).primaryColor;
    final backgroundColor = Theme.of(context).colorScheme.surface;
    final onboardingViewModel = Provider.of<OnboardingViewModel>(context);
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        elevation: 3,
        centerTitle: true,
        title: Text(
          'Onboarding',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // linha com "Passo X de Y" e "%":
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        stepText,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      percentText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // barra de progresso customizada:
                CustomProgressBar(
                  value: progressValue,
                  height: 6,
                  backgroundColor: Colors.grey.shade700,
                  fillColor: const Color(0xFFCCFF00),
                  borderRadius: 6,
                ),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCCFF00),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.sports_gymnastics,
                          color: backgroundColor,
                          size: 28,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Vamos personalizar sua jornada",
                        style: TextStyle(
                          fontSize: 35,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Precisamos de algumas informações para criar o plano perfeito para você :)",
                        style: TextStyle(fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Text('Quais dias você irá praticar atividades físicas?'),
                const SizedBox(height: 10),
                FittedBox(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedDaysHasError
                            ? Colors.red.shade700
                            : primaryColor,
                        width: 1,
                      ),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ...daysOfWeek.map((day) {
                            final dayLabel = day['label']!;
                            final dayValue = day['value']!;
                            final isSelected = _selectedDays.contains(dayValue);
                  
                            return DaySelectorItem(
                              day: dayLabel,
                              isSelected: isSelected,
                              hasError: _selectedDaysHasError,
                              selectedColor: Color(0xFFCCFF00),
                              onTap: () => _handleDaySelected(dayValue),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text('Atividade preferida'),
                const SizedBox(height: 10),
                Column(
                  children: [
                    RadioCardSelector<String>(
                      groupValue: _atividadeFavorita,
                      hasError: _atividadeFavoritaHasError,
                      itemsPerRow: 2,
                      onChanged: (String? newValue) {
                        setState(() {
                          _atividadeFavorita = newValue;
                          onboardingViewModel.setAtividadeFavorita(
                            _atividadeFavorita,
                          );
                          _atividadeFavoritaHasError = false;
                        });
                      },
                      options: const [
                        RadioCardOption(
                          value: 'gym',
                          label: 'Musculação',
                          icon: Icons.fitness_center,
                        ),
                        RadioCardOption(
                          value: 'run',
                          label: 'Corrida',
                          icon: Icons.directions_run,
                        ),
                        RadioCardOption(
                          value: 'bike',
                          label: 'Ciclismo',
                          icon: Icons.pedal_bike,
                        ),
                        RadioCardOption(
                          value: 'swim',
                          label: 'Natação',
                          icon: Icons.pool,
                        ),
                        RadioCardOption(
                          value: 'martial_arts',
                          label: 'Artes marciais',
                          icon: Icons.sports_martial_arts,
                        ),
                        RadioCardOption(
                          value: 'hike',
                          label: 'Trilhas',
                          icon: Icons.hiking,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: onboardingViewModel.isLoading
                        ? null
                        : () async {
                            final bool isDaysValid = _selectedDays.isNotEmpty;
                            final bool isAtividadeValid =
                                _atividadeFavorita != null;
                            if (isDaysValid && isAtividadeValid) {
                              onboardingViewModel.setDiasAtividade(
                                _selectedDays,
                              );
                              final success = await onboardingViewModel
                                  .saveOnboardingData();
                              userViewModel.completeOnboarding();
                              Navigator.pop(context);
                            } else {
                              if (!isDaysValid) {
                                setState(() => _selectedDaysHasError = true);
                              }
                              if (!isAtividadeValid) {
                                setState(
                                  () => _atividadeFavoritaHasError = true,
                                );
                              }
                            }
                          },
                    child: onboardingViewModel.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            "Continuar",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: const Text(
                    "© 2025 Todos os direitos reservados.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
