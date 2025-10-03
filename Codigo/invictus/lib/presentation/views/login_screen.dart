import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/login_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/register_screen.dart';
import 'package:invictus/presentation/views/onboarding_screen_1.dart';
import 'package:provider/provider.dart';

// ... imports inalterados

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
        title: const Text(
          "Entrar",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
      ),

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color.fromARGB(31, 255, 255, 255),
              width: 0.5,
            ),
          ),
        ),
        child: BottomAppBar(
          elevation: 0,
          color: Colors.transparent,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                "© 2025 Todos os direitos reservados.",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Align(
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
                    "Bem-vindo de volta!",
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

                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text(
                          "Lembrar-me",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFD4D4D4),
                          ),
                        ),
                        value: _rememberMe,
                        onChanged: (value) {
                          setState(() {
                            _rememberMe = value ?? false;
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        checkColor: const Color(0xFF373F50),
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Esqueci a senha",
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),
                SizedBox(
                  width: 300,
                  height: 43,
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
                            width: 40,
                            height: 70,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text("Entrar", style: TextStyle(fontSize: 22)),
                  ),
                ),

                const SizedBox(height: 50),
                Row(
                  children: [
                    const Expanded(child: Divider(thickness: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        "ou",
                        style: TextStyle(
                          color: Color(0xFFD4D4D4),
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(thickness: 1)),
                  ],
                ),
                const SizedBox(height: 50),

                OutlinedButton.icon(
                  icon: const Icon(
                    Icons.account_circle,
                    color: Color(0xFFD4D4D4),
                  ),
                  label: const Text("Continuar com Google"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterScreenStep2(),
                      ),
                    );
                  },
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
                        color: Colors
                            .white, // cor padrão herdada do tema/contraste
                      ),
                      children: const [
                        TextSpan(
                          text: "Não tem uma conta? ",
                          style: TextStyle(color: Color(0xFFD4D4D4)),
                        ),
                        TextSpan(
                          text: "Cadastre-se.",
                          style: TextStyle(
                            color: Color(
                              0xFFCCFF00,
                            ), // apenas esta parte em verde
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
      ),
    );
  }
}
