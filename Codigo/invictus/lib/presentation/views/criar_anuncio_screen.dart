import 'package:flutter/material.dart';


class CriarAnuncioPage extends StatefulWidget {
  const CriarAnuncioPage({super.key});

  @override
  State<CriarAnuncioPage> createState() => _CriarAnuncioPageState();
}

class _CriarAnuncioPageState extends State<CriarAnuncioPage> {
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Center(
        child: Text('Dashboard do Profissional: Usuário'),
      ),
    );
  }
}

