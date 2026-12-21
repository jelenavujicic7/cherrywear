import 'dart:typed_data';

import 'auth/image_picker_widget.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_session.dart';
import '../providers/user_provider.dart';
import '../services/account_validators.dart';

class EditAccount extends StatefulWidget {
  const EditAccount({super.key, required this.user});
  final Account user;

  @override
  State<EditAccount> createState() => _EditAccountState();
}

class _EditAccountState extends State<EditAccount> {
  final form = GlobalKey<FormState>();
  Uint8List? photo;
  String? imageUrl;
  String? profileName;
  bool photoChanged = false;
  late final contact = _loadProfile();

  Future<({String address, String phone})> _loadProfile() async {
    final session = context.read<AccountSession>();
    final userProvider = Provider.of<UserProvider?>(context, listen: false);
    if (userProvider != null && session.role == Role.customer) {
      final userModel = await userProvider.fetchUserInfo();
      if (userModel == null || userModel.userEmail != widget.user.email) {
        throw StateError('Nalog je promenjen.');
      }
      profileName = userModel.userName;
      imageUrl = userModel.imageUrl;
      photo = userModel.photo;
      if (userModel.userAddress != null || userModel.userPhone != null) {
        return (
          address: userModel.userAddress ?? '',
          phone: userModel.userPhone ?? '',
        );
      }
    }
    if (imageUrl == null) photo ??= await session.photo;
    return session.contact(widget.user.email);
  }

  String name = '', phone = '', address = '';
  bool saving = false;
  String? error;

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    form.currentState!.save();
    final session = context.read<AccountSession>();
    setState(() => saving = true);
    try {
      if (session.user != widget.user) throw StateError('Nalog je promenjen.');
      await session.saveProfile(
        photoChanged: photoChanged,
        name: name,
        phone: phone,
        address: address,
        photo: photo,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Podaci su sačuvani.')));
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = 'Čuvanje nije uspelo. Pokušaj ponovo.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Izmeni podatke')),
      body: SafeArea(
        child: FutureBuilder(
          future: contact,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Podaci nisu učitani. Pokušaj ponovo.'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final details = snapshot.requireData;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Text('Moji podaci', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    Center(
                      child: PickImageWidget(
                        pickedImage: photo,
                        imageUrl: imageUrl,
                        onChanged: (image) => setState(() {
                          photoChanged = true;
                          imageUrl = null;
                          photo = image;
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      initialValue: profileName ?? widget.user.name,
                      decoration: const InputDecoration(
                        labelText: 'Ime i prezime',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) => value!.trim().isEmpty
                          ? 'Unesite ime i prezime.'
                          : null,
                      onSaved: (value) => name = value!.trim(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: widget.user.email,
                      readOnly: true,
                      canRequestFocus: false,
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        prefixIcon: Icon(Icons.email_outlined),
                        suffixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: details.address,
                      keyboardType: TextInputType.streetAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Adresa stanovanja',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (value) => value!.trim().isEmpty
                          ? 'Unesite adresu stanovanja.'
                          : null,
                      onSaved: (value) => address = value!.trim(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: details.phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Broj telefona',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: AccountValidators.phone,
                      onSaved: (value) => phone = value!.trim(),
                    ),
                    const SizedBox(height: 24),
                    if (error != null)
                      Text(
                        error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    FilledButton(
                      onPressed: saving ? null : save,
                      child: Text(saving ? 'Čuvanje…' : 'Sačuvaj izmene'),
                    ),
                    TextButton(
                      onPressed: saving ? null : () => Navigator.pop(context),
                      child: const Text('Otkaži'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
