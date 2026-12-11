import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _course = TextEditingController();
  final _period = TextEditingController();
  String? _error;

  Future<void> _register() async {
    final err = await context.read<AppState>().register(
          name: _name.text,
          email: _email.text,
          password: _pass.text,
          course: _course.text,
          period: _period.text,
        );
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context); // a raiz já troca para o app sozinha
    } else {
      setState(() => _error = err);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _pass, _course, _period]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Text('Crie sua conta', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.dark)),
              const Text('Organize sua vida acadêmica com o UniOrganiza', style: TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Dados da conta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.dark)),
                    const SizedBox(height: 14),
                    TextField(controller: _name, decoration: const InputDecoration(hintText: 'Nome')),
                    const SizedBox(height: 10),
                    TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'E-mail')),
                    const SizedBox(height: 10),
                    TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(hintText: 'Senha (mín. 6 caracteres)')),
                    const SizedBox(height: 10),
                    TextField(controller: _course, decoration: const InputDecoration(hintText: 'Curso')),
                    const SizedBox(height: 10),
                    TextField(controller: _period, decoration: const InputDecoration(hintText: 'Período')),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                      ),
                    const SizedBox(height: 14),
                    PrimaryButton(label: 'Criar conta', onPressed: _register),
                  ]),
                ),
              ),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Já possui uma conta? Entrar')),
            ]),
          ),
        ),
      ),
    );
  }
}
