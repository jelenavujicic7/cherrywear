import 'package:provider/provider.dart';

import '../providers/account_session.dart';

import 'package:flutter/material.dart';

import '../services/my_app_functions.dart';
import 'auth/login.dart';
import 'auth/register.dart';
import 'inner_screen/wishlist.dart';
import 'inner_screen/orders_screen.dart';
import 'inner_screen/faq_screen.dart';
import 'inner_screen/view_recently.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onShowProducts});

  final VoidCallback onShowProducts;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  Future<void> _confirmLogout() => MyAppFunctions.showErrorOrWarningDialog(
    context: context,
    isError: false,
    title: 'Odjava',
    subtitle: 'Da li želite da se odjavite?',
    confirmText: 'Odjavi se',
    fct: context.read<AccountSession>().logout,
  );

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final user = context.watch<AccountSession>().user;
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
                user == null
                    ? 'Prijavite se da biste pristupili svom nalogu.'
                    : user.name.isEmpty
                    ? user.email
                    : user.name,
                style: titleStyle,
              ),
            ),
            if (user != null && user.name.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(user.email),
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
                  if (user != null) ...[
                    CustomListTile(
                      icon: Icons.receipt_long_outlined,
                      text: 'Istorija porudžbina',
                      function: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => OrdersScreen(email: user.email),
                        ),
                      ),
                    ),
                    CustomListTile(
                      icon: Icons.favorite_border,
                      text: 'Favoriti',
                      function: () async {
                        final browse = await Navigator.pushNamed(
                          context,
                          WishlistScreen.routeName,
                        );
                        if (mounted && browse == true) widget.onShowProducts();
                      },
                    ),
                  ],
                  CustomListTile(
                    icon: Icons.history_rounded,
                    text: 'Nedavno pregledano',
                    function: () async {
                      final browse = await Navigator.pushNamed(
                        context,
                        ViewedRecentlyScreen.routeName,
                      );
                      if (mounted && browse == true) widget.onShowProducts();
                    },
                  ),
                  const SizedBox(height: 10),
                  const Divider(thickness: 2),
                  Text('Pomoć i podrška', style: titleStyle),
                  CustomListTile(
                    icon: Icons.help_outline_rounded,
                    text: 'Često postavljana pitanja',
                    function: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const FaqScreen(),
                      ),
                    ),
                  ),
                  const Divider(thickness: 2),
                  Text('Podešavanja', style: titleStyle),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            Center(
              child: ElevatedButton.icon(
                onPressed: user == null
                    ? () => context.read<AccountSession>().openAuth(
                        context,
                        const LoginScreen(),
                      )
                    : _confirmLogout,
                icon: Icon(user == null ? Icons.login : Icons.logout),
                label: Text(user == null ? 'Prijavi se' : 'Odjavi se'),
              ),
            ),
            if (user == null)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  const Text('Nemate nalog?'),
                  TextButton(
                    onPressed: () => context.read<AccountSession>().openAuth(
                      context,
                      const RegisterScreen(),
                    ),
                    child: const Text('Registruj se'),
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
