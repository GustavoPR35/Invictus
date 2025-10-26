import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/onboarding_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/widgets/radiocard_selector.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/viewmodels/register_viewmodel.dart';
import 'package:invictus/presentation/widgets/progress/custom_progress_bar.dart';
import 'package:invictus/presentation/views/onboarding_screen_2.dart';

class OnboardingStep1 extends StatefulWidget {
  const OnboardingStep1({super.key});

  @override
  State<OnboardingStep1> createState() => _OnboardingStep1State();
}

class _OnboardingStep1State extends State<OnboardingStep1> {
  final _formKey = GlobalKey<FormState>();
  final int step = 1;
  final int totalSteps = 2;
  final double progressValue = 0.50; // 50%

  String? _sexo;
  String? _pronome;
  String? _selectedObjective;

  bool _objectiveHasError = false;
  bool _pronomeHasError = false;
  bool _sexoHasError = false;

  @override
  Widget build(BuildContext context) {
    final String stepText = 'Passo $step de $totalSteps';
    final String percentText = '${(progressValue * 100).round()}%';
    final onboardingViewModel = Provider.of<OnboardingViewModel>(context);
    final primaryColor = Theme.of(context).primaryColor;
    final textColor = Theme.of(context).textTheme.bodyLarge!.color;
    final backgroundColor = Theme.of(context).colorScheme.surface;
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    child: Column(
                      children: [
                        // Circulo com o coraçãozinho
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: Color(0xFFCCFF00),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite, // coração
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
                  // Cards
                  ObjectiveCard(
                    title: 'Perder peso',
                    subtitle: 'Reduzir gordura corporal',
                    icon: Icons.monitor_weight,
                    hasError: _objectiveHasError,
                    isSelected: _selectedObjective == 'lose_weight',
                    onTap: () {
                      setState(() {
                        _selectedObjective = 'lose_weight';
                        _objectiveHasError = false;
                        onboardingViewModel.setObjetivo('lose_weight');
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  ObjectiveCard(
                    title: 'Ganhar massa muscular',
                    subtitle: 'Aumentar músculos',
                    icon: Icons.fitness_center,
                    hasError: _objectiveHasError,
                    isSelected: _selectedObjective == 'hypertrophy',
                    onTap: () {
                      setState(() {
                        _selectedObjective = 'hypertrophy';
                        _objectiveHasError = false;
                        onboardingViewModel.setObjetivo('hypertrophy');
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  ObjectiveCard(
                    title: 'Manter peso',
                    subtitle: 'Vida mais saudável',
                    icon: Icons.balance,
                    hasError: _objectiveHasError,
                    isSelected: _selectedObjective == 'healthy_life',
                    onTap: () {
                      setState(() {
                        _selectedObjective = 'healthy_life';
                        _objectiveHasError = false;
                        onboardingViewModel.setObjetivo('healthy_life');
                      });
                    },
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "Peso atual",
                      labelStyle: TextStyle(color: primaryColor),
                      suffixText: 'kg',
                      suffixStyle: TextStyle(color: Color(0xFFA3A3A3)),
                      filled: true,
                      fillColor: backgroundColor,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: primaryColor, width: 2),
                      ),
                    ),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (String valor) {
                      final valorLimpo = valor.replaceAll(',', '.');
                      double? peso = double.tryParse(valorLimpo);
                      onboardingViewModel.setPeso(peso);
                    },
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'O peso é obrigatório';
                      }
                      double? peso = double.tryParse(valor);
                      if (peso == null) {
                        return 'Por favor, preencha o peso';
                      }
                      if (peso <= 0.0) {
                        return 'Por favor, digite um peso válido';
                      }
                      return null;
                    },
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "Altura",
                      labelStyle: TextStyle(color: primaryColor),
                      suffixText: 'cm',
                      suffixStyle: TextStyle(color: Color(0xFFA3A3A3)),
                      filled: true,
                      fillColor: backgroundColor,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: primaryColor,
                          width: 1,
                        ), // change color here
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: primaryColor, width: 2),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (String valor) {
                      int? altura = int.tryParse(valor);
                      onboardingViewModel.setAltura(altura);
                    },
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'A altura é obrigatória';
                      }
                      int? altura = int.tryParse(valor);
                      if (altura == null) {
                        return 'Por favor, preencha a altura';
                      }
                      if (altura <= 0 || altura >= 250) {
                        return 'Por favor, digite uma altura válida';
                      }
                      return null;
                    },
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                  ),
                  const SizedBox(height: 15),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return DropdownMenu(
                        width: constraints.maxWidth,
                        inputDecorationTheme: InputDecorationTheme(
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(color: primaryColor),
                          filled: true,
                          fillColor: backgroundColor,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _pronomeHasError
                                  ? Colors.red.shade700
                                  : primaryColor,
                              width: _pronomeHasError ? 2 : 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: _pronomeHasError
                                  ? Colors.red.shade700
                                  : primaryColor,
                              width: 2,
                            ),
                          ),
                        ),
                        label: Text("Pronome"),
                        onSelected: (pronome) {
                          if (pronome != null) {
                            setState(() {
                              _pronome = pronome;
                              _pronomeHasError = false;
                              onboardingViewModel.setPronome(pronome);
                            });
                          }
                        },
                        dropdownMenuEntries: <DropdownMenuEntry<String>>[
                          DropdownMenuEntry(value: "ele", label: "Ele/Dele"),
                          DropdownMenuEntry(value: "ela", label: "Ela/Dela"),
                          DropdownMenuEntry(value: "elu", label: "Elu/Delu"),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  Column(
                    children: [
                      RadioCardSelector<String>(
                        groupValue: _sexo,
                        onChanged: (String? newValue) {
                          setState(() {
                            _sexo = newValue;
                            _sexoHasError = false;
                            onboardingViewModel.setSexo(newValue);
                          });
                        },
                        hasError: _sexoHasError,
                        options: const [
                          RadioCardOption(
                            value: 'm',
                            label: 'Masculino',
                            icon: Icons.male,
                          ),
                          RadioCardOption(
                            value: 'f',
                            label: 'Feminino',
                            icon: Icons.female,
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
                          : () {
                              final bool isFormValid =
                                  _formKey.currentState?.validate() ?? false;
                              final bool isObjectiveValid =
                                  _selectedObjective != null;
                              final bool isSexoValid = _sexo != null;
                              final bool isPronomeValid = _pronome != null;
                              if (isFormValid &&
                                  isObjectiveValid &&
                                  isSexoValid &&
                                  isPronomeValid) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const OnboardingScreen2(),
                                  ),
                                );
                              } else {
                                if (!isObjectiveValid) {
                                  setState(() => _objectiveHasError = true);
                                }
                                if (!isSexoValid) {
                                  setState(() => _sexoHasError = true);
                                }
                                if (!isPronomeValid) {
                                  setState(() => _pronomeHasError = true);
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
                  const SizedBox(
                    width: double.infinity,
                    child: Text(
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
      ),
    );
  }
}

class ObjectiveCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool hasError;

  const ObjectiveCard({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.hasError = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final textColor = Theme.of(context).textTheme.bodyLarge!.color;
    final unselectedWidget = Theme.of(context).unselectedWidgetColor;
    final backgroundColor = Theme.of(context).colorScheme.surface;
    final Color borderColor;
    if (hasError) {
      borderColor = Colors.red.shade700;
    } else {
      borderColor = primaryColor;
    }
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: hasError ? 2 : 1),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withAlpha(85),
                    blurRadius: 5,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: unselectedWidget,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: backgroundColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, color: textColor)),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: primaryColor),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: isSelected,
              checkColor: surfaceColor,
              activeColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              side: BorderSide(color: Color(0xFFA3A3A3)),
              onChanged: (value) {
                onTap();
              },
            ),
          ],
        ),
      ),
    );
  }
}
