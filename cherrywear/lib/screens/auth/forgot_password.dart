import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../services/account_validators.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  final String email;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late String address = widget.email;
  bool sending = false;

  Future<void> requestLink(BuildContext context) async {
    FocusScope.of(context).unfocus();
    if (sending ||
        !Form.of(context).validate() ||
        context.read<UserProvider?>() == null) {
      return;
    }
    sending = true;
    var message =
        'Ako nalog postoji, link za promenu lozinke stići će na vaš e-mail. Proverite i folder Spam.';
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: address.trim());
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') {
        message = 'Slanje nije uspelo. Pokušajte ponovo kasnije.';
      }
    } finally {
      sending = false;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('CherryWear')),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Form(
            child: Builder(
              builder: (context) => ListView(
                padding: const EdgeInsets.all(24),
                physics: const BouncingScrollPhysics(),
                children: [
                  Icon(
                    Icons.lock_reset_rounded,
                    size: 144,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Zaboravljena lozinka',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Unesite e-mail adresu svog naloga da biste zatražili '
                    'link za promenu lozinke.',
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    initialValue: widget.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      hintText: 'ana@example.com',
                      prefixIcon: Icon(Icons.mail_outline),
                      filled: true,
                    ),
                    validator: AccountValidators.email,
                    onChanged: (value) => address = value,
                    onFieldSubmitted: (_) => requestLink(context),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => requestLink(context),
                    icon: const Icon(Icons.send),
                    label: const Text('Zatraži link'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
