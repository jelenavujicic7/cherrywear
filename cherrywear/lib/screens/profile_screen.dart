import 'package:flutter/material.dart';

import 'auth/login.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleLarge?.copyWith(
      color: theme.colorScheme.primary,
    );

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/user/logo.png'),
        ),
        title: const Text('Moj profil'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Prijavite se da biste pristupili svom nalogu.',
                style: titleStyle,
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: 5),
                  Text('Opšte', style: titleStyle),
                  const SizedBox(height: 10),
                  const CustomListTile(
                    icon: Icons.history_rounded,
                    text: 'Nedavno pregledano',
                  ),
                  const CustomListTile(
                    icon: Icons.location_on_outlined,
                    text: 'Adrese',
                  ),
                  const SizedBox(height: 10),
                  const Divider(thickness: 2),
                  Text('Podešavanja', style: titleStyle),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.login),
                label: const Text('Prijavi se'),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                const Text('Nemate nalog?'),
                const TextButton(
                  onPressed: null,
                  child: Text('Registruj se'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CustomListTile extends StatelessWidget {
  const CustomListTile({
    super.key,
    required this.icon,
    required this.text,
    this.function,
  });

  final IconData icon;
  final String text;
  final VoidCallback? function;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: function,
      enabled: function != null,
      title: Text(text),
      leading: Icon(icon, size: 34),
      trailing: const Icon(Icons.arrow_forward_ios_rounded),
    );
  }
}
