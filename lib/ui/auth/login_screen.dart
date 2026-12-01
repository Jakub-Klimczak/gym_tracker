import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/generated/app_localizations.dart';
import '../workouts/workouts_view_model.dart';
import 'auth_view_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final user = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    user.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final auth = context.read<AuthViewModel>();
    final workouts = context.read<WorkoutsViewModel>();
    if (await auth.signIn(user.text.trim(), password.text)) {
      await workouts.load(auth.token!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l.appName)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              Text(l.signIn, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 20),
              TextField(
                controller: user,
                decoration: InputDecoration(labelText: l.user),
              ),
              TextField(
                controller: password,
                obscureText: true,
                decoration: InputDecoration(labelText: l.password),
                onSubmitted: (_) => submit(),
              ),
              if (auth.failed)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(l.loginFailed),
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: auth.busy ? null : submit,
                child: Text(auth.busy ? l.loading : l.signIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
