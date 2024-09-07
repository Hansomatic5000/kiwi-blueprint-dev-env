//lib/platform/presentation/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/login_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginLoading) {
            // Zeige einen Lade-Indikator während der Anmeldung
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Anmeldung läuft...')),
            );
          } else if (state is LoginSuccess) {
            // Leite zum Dashboard um, wenn die Anmeldung erfolgreich ist
            Navigator.pushReplacementNamed(context, '/dashboard');
          } else if (state is LoginFailure) {
            // Zeige Fehlermeldung
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Fehler bei der Anmeldung: ${state.error}')),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'E-Mail'),
              ),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Passwort'),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  context.read<LoginBloc>().loginUser(
                    _emailController.text,
                    _passwordController.text,
                  );
                },
                child: const Text('Anmelden'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
