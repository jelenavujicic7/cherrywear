import 'package:flutter/material.dart';

import '../../services/account_validators.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  final String email;

  void _requestLink(BuildContext context) {
    FocusScope.of(context).unfocus();
    Form.of(context).validate();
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
                    initialValue: email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      hintText: 'ana@example.com',
                      prefixIcon: Icon(Icons.mail_outline),
                      filled: true,
                    ),
                    validator: AccountValidators.email,
                    onFieldSubmitted: (_) => _requestLink(context),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _requestLink(context),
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
