import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../services/account_validators.dart';
import '../../services/staff_accounts.dart';
import '../../services/local_account_store.dart';
import '../../services/my_app_functions.dart' show MyAppFunctions;
import '../../widgets/auth/image_picker_widget.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String _name = '';
  String _email = '';
  String _address = '';
  String _phone = '';
  bool _isSubmitting = false;
  String _repeatPassword = '';
  Uint8List? _pickedImage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState!.validate();
    if (_repeatPassword.isNotEmpty &&
        _repeatPassword != _passwordController.text) {
      MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        title: 'Lozinke se ne podudaraju',
        subtitle: 'Proverite lozinku i ponovljenu lozinku.',
      );
      return;
    }
    if (!isValid) return;

    var email = _email;
    final name = _name;
    final address = _address;
    final phone = _phone;
    setState(() => _isSubmitting = true);
    final users = context.read<UserProvider?>();
    bool created = false;
    try {
      if (users != null) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: email,
              password: _passwordController.text,
            );
        created = true;
        final user = credential.user!;
        email = user.email!;
        final profile = UserModel(
          userId: user.uid,
          userName: name,
          userEmail: email,
          userAddress: address,
          userPhone: phone,
          userImage: UserModel.encodePhoto(_pickedImage),
          createdAt: Timestamp.now(),
          userCart: [],
          userWish: [],
        );
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(profile.toMap());
        await users.fetchUserInfo();
      }
      final existingName = users == null
          ? await LocalAccountStore.findName(email)
          : null;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
        if (created) await users?.signOut();
        return;
      }
      if (existingName != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ovaj e-mail je već registrovan.')),
        );
        return;
      }
      if (users == null) {
        await LocalAccountStore.save(
          email: email,
          name: name,
          address: address,
          phone: phone,
          photo: _pickedImage,
        );
      }
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
        if (created) await users?.signOut();
        return;
      }
      Navigator.of(context).pop((name: name, email: email));
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'email-already-in-use' => 'Ovaj e-mail je već registrovan.',
        'weak-password' => 'Izaberite jaču lozinku.',
        'invalid-email' => 'Unesite ispravan e-mail.',
        _ => 'Registracija nije uspela. Proverite internet vezu.',
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } on Exception {
      if (created) {
        await users?.signOut();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Nalog je kreiran. Prijavite se ponovo da završite učitavanje profila.',
            ),
          ),
        );
        return;
      }
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nalog nije moguće sačuvati.')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Registracija')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/user/logo.png', height: 60),
                  const SizedBox(width: 12),
                  Text(
                    'Cherrywear',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text('Kreirajte nalog', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 24),
              Center(
                child: PickImageWidget(
                  pickedImage: _pickedImage,
                  onChanged: (image) => setState(() => _pickedImage = image),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Ime i prezime',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                keyboardType: TextInputType.name,
                onChanged: (value) => _name = value.trim(),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Unesite ime i prezime.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) => _email = value.trim(),
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) => StaffAccount.reserved(value ?? '')
                    ? 'Ova e-mail adresa je rezervisana.'
                    : AccountValidators.email(value),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Adresa stanovanja',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.next,
                onChanged: (value) => _address = value.trim(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Unesite adresu stanovanja.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Broj telefona',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                textInputAction: TextInputAction.next,
                onChanged: (value) => _phone = value.trim(),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: AccountValidators.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Lozinka',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Prikaži lozinke'
                        : 'Sakrij lozinke',
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  final password = value ?? '';
                  if (password.runes.length < 8 ||
                      !RegExp(r'[0-9]').hasMatch(password)) {
                    return 'Slaba lozinka: unesite najmanje 8 znakova i jedan broj.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Ponovite lozinku',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onChanged: (value) => _repeatPassword = value,
                onFieldSubmitted: (_) => _register(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ponovite lozinku.';
                  }
                  if (value != _passwordController.text) {
                    return 'Lozinke se ne podudaraju.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 36),
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _register,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Registruj se'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
