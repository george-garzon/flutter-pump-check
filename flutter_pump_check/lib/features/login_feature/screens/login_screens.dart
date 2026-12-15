import 'package:flutter/material.dart';
import '../widgets/account_actions.dart';

class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.login),
          label: const Text('Sign in'),
          onPressed: () => showSignInOptions(context),
        ),
      ),
    );
  }
}
