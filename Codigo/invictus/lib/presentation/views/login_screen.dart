import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/login_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/register_screen_step_2.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberMe = false;

  void _showErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Dados inválidos"),
          content: const Text("Usuário e/ou senha incorreto(a)"),
          actions: <Widget>[
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fechar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<LoginViewModel>(context, listen: true);
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        elevation: 3,
        centerTitle: true,
        title: Text(
          "Entrar",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
      ),
      body: Align(
        alignment: Alignment(0, -0.6),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Bem vindo de volta!",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFCCFF00),
                ),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 5),
              const Text(
                "Entre na sua conta.",
                style: TextStyle(fontSize: 14, color: Color(0xFFD4D4D4)),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 70),
              TextField(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "E-mail",
                ),
                onChanged: viewModel.setEmail,
              ),
              const SizedBox(height: 20),
              TextField(
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: "Senha",
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                obscureText: _obscurePassword,
                onChanged: viewModel.setSenha,
              ),

              /// Lembrar-me e Esqueci a senha
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text(
                        "Lembrar-me",
                        style: TextStyle(fontSize: 14),
                      ),
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // coloque ação de esqueceu senha aqui
                    },
                    child: const Text(
                      "Esqueci a senha",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: viewModel.isLoading
                      ? null
                      : () async {
                          final success = await viewModel.login();
                          if (!success) {
                            _showErrorDialog(context);
                          } else {
                            userViewModel.setLoggedIn(true);
                          }
                        },
                  child: viewModel.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Entrar"),
                ),
              ),

              /// Alternativas de login
              const SizedBox(height: 50),
              Row(
                children: [
                  Expanded(child: Divider(thickness: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      "ou",
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  ),
                  Expanded(child: Divider(thickness: 1)),
                ],
              ),
              const SizedBox(height: 50),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: Icon(Icons.account_circle, color: Colors.red[600]),
                  label: const Text("Continuar com Google"),
                  onPressed: () {
                    // apenas simulação
                  },
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterScreenStep2(),
                    ),
                  );
                },
                child: const Text(
                  "Não tem uma conta? Cadastre-se.",
                  style: TextStyle(fontSize: 16),
                ),
              ),

              /// Footer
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
    );
  }
}
