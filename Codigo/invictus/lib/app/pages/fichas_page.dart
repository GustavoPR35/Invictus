import 'package:flutter/material.dart';

class FichasPage extends StatelessWidget {
  @override
  const FichasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [const Text("Fichas")],
        ),
      ),
    );
  }
}
