import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/viewmodels/register_viewmodel.dart';
import 'package:invictus/presentation/widgets/progress/custom_progress_bar.dart';
import 'register_screen_step_2.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});
  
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
  final int totalSteps = 3;
  final double progressValue = 0.33;
  
  @override
  Widget build(BuildContext context) {
    final String stepText = 'Passo $step de $totalSteps';
    final String percentText = '${(progressValue * 100).round()}%';
    final viewModel = Provider.of<RegisterViewModel>(context);
    
    return Scaffold(
    appBar: AppBar(
        elevation: 3,
        centerTitle: true,
        title: Text(
          'Cadastro',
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
      body: Align(
        alignment: const Alignment(0, -0.6),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: const Text(
                  "Bem Vindo de volta!",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFCCFF00),
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.centerLeft,
                child: const Text(
                  "Entre na sua conta.",
                  style: TextStyle(fontSize: 14, color: Color(0xFFD4D4D4)),
                  textAlign: TextAlign.left,
                ),
              ),

              const SizedBox(height: 70),
              TextField(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "E-mail",
                  fillColor: Color(0xFFD4D4D4),
                  labelStyle: TextStyle(color: Color(0xFFD4D4D4)),
                ),
              
                onChanged: viewModel.setEmail,
              ),
              const SizedBox(height: 20),
              TextField(
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: "Senha",
                  fillColor: Color(0xFFD4D4D4),
                  labelStyle: TextStyle(color: Color(0xFFD4D4D4)),
                  suffixIcon: IconButton(
                    icon: Icon(
                          Icons.visibility_off,
                    ),
                    onPressed: () {
                    },
                  ),
                ),
                onChanged: viewModel.setSenha,
              ),

              const SizedBox(height: 50),
              Row(
                children: [
                  const Expanded(child: Divider(thickness: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      "ou",
                      style: TextStyle(color: Color(0xFFD4D4D4), fontSize: 16),
                    ),
                  ),
                  const Expanded(child: Divider(thickness: 1)),
                ],
              ),
              const SizedBox(height: 50),

              OutlinedButton.icon(
                icon: const Icon(Icons.account_circle, color: Color(0xFFD4D4D4)),
                label: const Text("Continuar com Google"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterScreenStep2(),
                    ),
                  );},
                style: OutlinedButton.styleFrom(
                  fixedSize: const Size(500, 50), 
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8), 
                  ),
                  side: const BorderSide(color: Color(0xFFD4D4D4)),
                  alignment: Alignment.center,
                  backgroundColor: const Color.fromARGB(255, 53, 60, 77),
                ),
              ),

              const SizedBox(height: 50),

              // "cadastre-se" em verde
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterScreen(),
                    ),
                  );
                },
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white, // cor padrão herdada do tema/contraste
                    ),
                    children: const [
                      TextSpan(text: "Não tem uma conta? ", style: TextStyle(color: Color(0xFFD4D4D4))),
                      TextSpan(
                        text: "Cadastre-se.",
                        style: TextStyle(
                          color: Color(0xFFCCFF00), // apenas esta parte em verde
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
