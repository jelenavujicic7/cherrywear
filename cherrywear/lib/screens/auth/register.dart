import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/local_account_store.dart';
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
  XFile? _pickedImage;

  Future<void> localImagePicker() async {
    final imagePicker = ImagePicker();
    final action = await imagePickerDialog(context);
    if (!mounted || action == null) return;
    if (action == PictureAction.remove) {
      setState(() => _pickedImage = null);
      return;
    }
    try {
      final image = await imagePicker.pickImage(
        source: action == PictureAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 800,
      );
      if (mounted && image != null) setState(() => _pickedImage = image);
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izbor slike nije uspeo. Proverite dozvole.'),
        ),
      );
    }
  }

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
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Lozinke se ne podudaraju'),
          content: const Text('Proverite lozinku i ponovljenu lozinku.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('U redu'),
            ),
          ],
        ),
      );
      return;
    }
    if (!isValid) return;

    final email = _email;
    final name = _name;
    final address = _address;
    final phone = _phone;
    setState(() => _isSubmitting = true);
    try {
      final existingName = await LocalAccountStore.findName(email);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (existingName != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ovaj e-mail je već registrovan.')),
        );
        return;
      }
      await LocalAccountStore.save(
        email: email,
        name: name,
        address: address,
        phone: phone,
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.of(context).pop((name: name, email: email));
    } on Exception {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokalni nalog nije moguće sačuvati.')),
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
                  function: localImagePicker,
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
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isEmpty) return 'Unesite broj telefona.';
                  final digits = phone.replaceAll(RegExp(r'[ ()-]'), '');
                  if (!RegExp(r'^\+?[0-9]+$').hasMatch(digits)) {
                    return 'Unesite ispravan broj telefona.';
                  }
                  return null;
                },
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
