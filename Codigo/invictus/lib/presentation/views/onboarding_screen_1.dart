import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/onboarding_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/viewmodels/register_viewmodel.dart';
import 'package:invictus/presentation/widgets/progress/custom_progress_bar.dart';
import 'package:invictus/presentation/views/onboarding_screen_2.dart';

class RegisterScreenStep2 extends StatefulWidget {
  const RegisterScreenStep2({super.key});

  @override
  State<RegisterScreenStep2> createState() => _RegisterScreenStep2State();
}

class _RegisterScreenStep2State extends State<RegisterScreenStep2> {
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

  final int step = 1;
  final int totalSteps = 2;
  final double progressValue = 0.50; // 50%

  String? _genero;

  @override
  Widget build(BuildContext context) {
    final String stepText = 'Passo $step de $totalSteps';
    final String percentText = '${(progressValue * 100).round()}%';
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
                    children: [
                      // Circulo com o coraçãozinho
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCCFF00),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite, // coração
                          color: Color(0xFF373F50),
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
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreenStep3(),
                            ),
                          );
                        },
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all<Color>(
                            const Color(0xFF868A92),
                          ),
                        ),
                        child: Text(
                          "Pular",
                          style: TextStyle(fontSize: 15, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Cards
                _ObjectiveCardStateful(
                  title: 'Perder peso',
                  subtitle: 'Reduzir gordura corporal',
                  icon: Icons.monitor_weight,
                ),
                const SizedBox(height: 12),
                _ObjectiveCardStateful(
                  title: 'Ganhar massa muscular',
                  subtitle: 'Aumentar músculos',
                  icon: Icons.bike_scooter_sharp,
                ),
                const SizedBox(height: 12),
                _ObjectiveCardStateful(
                  title: 'Manter peso',
                  subtitle: 'Vida mais saudável',
                  icon: Icons.balance,
                ),
                const SizedBox(height: 30),
                TextField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: "Peso atual",
                    labelStyle: TextStyle(color: Color(0xFFA3A3A3)),
                    suffixText: 'kg',
                    suffixStyle: TextStyle(color: Color(0xFFA3A3A3)),
                    filled: true,
                    fillColor: Color(0xFF303A4F),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Color(0xFF1F2C4C),
                        width: 2,
                      ), // change color here
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Color(0xFFA3A3A3),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: "Altura",
                    labelStyle: TextStyle(color: Color(0xFFA3A3A3)),
                    suffixText: 'cm',
                    suffixStyle: TextStyle(color: Color(0xFFA3A3A3)),
                    filled: true,
                    fillColor: Color(0xFF303A4F),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Color(0xFF1F2C4C),
                        width: 2,
                      ), // change color here
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Color(0xFFA3A3A3),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: "Idade",
                    labelStyle: TextStyle(color: Color(0xFFA3A3A3)),
                    filled: true,
                    fillColor: Color(0xFF303A4F),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Color(0xFF1F2C4C),
                        width: 2,
                      ), // change color here
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Color(0xFFA3A3A3),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Text('Sexo'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _genero = 'm';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Color(0xFF303A4F),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color(0xFF212F4C),
                              width: 1.6,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.male, color: Color(0xFFA3A3A3)),
                              Text(
                                'Masculino',
                                style: TextStyle(color: Color(0xFFA3A3A3)),
                              ),
                              Radio<String>(
                                fillColor: WidgetStateProperty.all(
                                  Color(0xFFA3A3A3),
                                ),
                                value: 'm',
                                groupValue: _genero,
                                onChanged: (String? value) {
                                  setState(() {
                                    _genero = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _genero = 'f';
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Color(0xFF303A4F),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color(0xFF212F4C),
                              width: 1.6,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.female, color: Color(0xFFA3A3A3)),
                              Text(
                                'Feminino',
                                style: TextStyle(color: Color(0xFFA3A3A3)),
                              ),
                              Radio<String>(
                                fillColor: WidgetStateProperty.all(
                                  Color(0xFFA3A3A3),
                                ),
                                value: 'f',
                                groupValue: _genero,
                                onChanged: (String? value) {
                                  setState(() {
                                    _genero = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RegisterScreenStep3(),
                              ),
                            );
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
    );
  }
}

class _ObjectiveCardStateful extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  // Adiciona as variáveis no construtor
  const _ObjectiveCardStateful({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  _ObjectiveCardStatefulState createState() => _ObjectiveCardStatefulState();
}

class _ObjectiveCardStatefulState extends State<_ObjectiveCardStateful> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selected = !_selected;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Color(0xFF303A4F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFF212F4C), width: 1.6),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: Color(0xFFA3A3A3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.icon, color: Color(0xFF303A4F)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(fontSize: 16, color: Color(0xFFD3D3D3)),
                  ),
                  Text(
                    widget.subtitle,
                    style: TextStyle(fontSize: 13, color: Color(0xFFA3A3A3)),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: _selected,
              checkColor: Colors.black,
              activeColor: Color(0xFFCCFF00),
              shape: RoundedRectangleBorder(
                // Pra ficar um círculo
                borderRadius: BorderRadius.circular(10),
              ),
              side: BorderSide(color: Color(0xFFA3A3A3)),
              onChanged: (value) {
                setState(() {
                  _selected = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
