import 'package:flutter/material.dart';

class AdicionarExercicioPage extends StatefulWidget {
  const AdicionarExercicioPage({super.key});

  @override
  State<AdicionarExercicioPage> createState() => _AdicionarExercicioPageState();
}

class _AdicionarExercicioPageState extends State<AdicionarExercicioPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Exericício'),
      ),
      body: Center(
        child: Text('Página de registro de exercícios'),
      ),
    );
  }
}

