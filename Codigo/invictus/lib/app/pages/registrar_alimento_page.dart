import 'package:flutter/material.dart';

class RegistrarAlimentoPage extends StatefulWidget {
  const RegistrarAlimentoPage({super.key});

  @override
  State<RegistrarAlimentoPage> createState() => _RegistrarAlimentoPageState();
}

class _RegistrarAlimentoPageState extends State<RegistrarAlimentoPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Alimento'),
      ),
      body: Center(
        child: Text('Página de registro de alimentos'),
      ),
    );
  }
}

