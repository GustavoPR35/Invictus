import 'package:flutter/material.dart';

class MaisPage extends StatelessWidget {
  @override
  const MaisPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [const Text("Mais opções")],
        ),
      ),
    );
  }
}
