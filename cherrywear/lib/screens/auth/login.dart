import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../services/local_account_store.dart';
import '../../services/staff_accounts.dart';
import 'forgot_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  String _password = '';
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final email = _email;
    if (StaffAccount.reserved(email)) {
      final staff = StaffAccount.authenticate(email, _password);
      if (staff == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pogrešan e-mail ili lozinka.')),
        );
        return;
      }
      Navigator.of(context).pop(staff);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final users = context.read<UserProvider?>();
      if (users != null) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: _password,
        );
        try {
          final profile = (await users.fetchUserInfo())!;
          if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
            await users.signOut();
            return;
          }
          Navigator.of(context)
              .pop((name: profile.userName, email: profile.userEmail));
        } catch (_) {
          await users.signOut();
          rethrow;
        }
        return;
      }
      final name = await LocalAccountStore.findName(email);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (name == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ovaj e-mail nije registrovan. Prvo se registrujte.'),
          ),
        );
        return;
      }
      Navigator.of(context).pop((name: name, email: email));
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'network-request-failed' => 'Proverite internet vezu.',
        'too-many-requests' => 'Previše pokušaja. Pokušajte kasnije.',
        _ => 'Pogrešan e-mail ili lozinka.',
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } on Exception {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nalog nije moguće učitati.')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prijava')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(child: Image.asset('assets/user/logo.png', height: 96)),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(labelText: 'E-mail'),
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) => _email = value.trim(),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                    return 'Unesite ispravnu e-mail adresu.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Lozinka'),
                obscureText: true,
                onChanged: (value) => _password = value,
                onFieldSubmitted: (_) => _submit(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Unesite lozinku.';
                  }
                  return null;
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          FocusScope.of(context).unfocus();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ForgotPasswordScreen(email: _email),
                            ),
                          );
                        },
                  child: const Text('Zaboravljena lozinka?'),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: const Text('Prijavi se'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
