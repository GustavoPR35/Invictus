import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/viewmodels/register_viewmodel.dart';
import 'package:invictus/presentation/widgets/progress/custom_progress_bar.dart';

class RegisterScreenStep3 extends StatefulWidget {
  const RegisterScreenStep3({super.key});

  @override
  State<RegisterScreenStep3> createState() => _RegisterScreenStep3State();
}

class _RegisterScreenStep3State extends State<RegisterScreenStep3> {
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

  final int step = 3;
  final int totalSteps = 3;
  final double progressValue = 0.99; // 66%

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
                        onPressed: () {},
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
                Text('Quantas vezes você irá praticar a atividade?'),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Color(0xFF303A4F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Color(0xFF212F4C), width: 1.6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Color(0xFF194D65),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('D', textAlign: TextAlign.center,),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: viewModel.isLoading
                        ? null
                        : () async {
                            final success = await viewModel.register();
                            if (!success) {
                              _showErrorDialog(
                                context,
                                'Preencha todos os campos corretamente.',
                              );
                            } else {
                              Navigator.pop(context);
                            }
                          },
                    child: viewModel.isLoading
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
                const Text(
                  "© 2025 Todos os direitos reservados.",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}