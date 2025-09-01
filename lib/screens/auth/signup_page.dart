import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/app_button.dart';
import '../../routes/app_routes.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  void signUp() async {
    if (passwordController.text != confirmController.text) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    await ref
        .read(authStateProvider.notifier)
        .signUp(emailController.text, passwordController.text);

    final state = ref.read(authStateProvider);
    state.when(
      data: (user) {
        if (user != null) {
          Navigator.pushReplacementNamed(context, AppRoutes.profileSetup);
        }
      },
      loading: () => null,
      error: (e, _) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppTextField(controller: emailController, hintText: "Email"),
            const SizedBox(height: 12),
            AppTextField(controller: passwordController, hintText: "Password", obscureText: true),
            const SizedBox(height: 12),
            AppTextField(controller: confirmController, hintText: "Confirm Password", obscureText: true),
            const SizedBox(height: 24),
            AppButton(text: "Sign Up", onPressed: signUp),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              child: const Text("Already have an account? Login"),
            ),
          ],
        ),
      ),
    );
  }
}
