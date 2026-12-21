import '../screens/management.dart';
import '../screens/inner_screen/view_recently.dart';
import 'edit_account.dart';
import 'loyalty_card.dart';
import '../screens/inner_screen/loyalty_screen.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_session.dart';
import '../providers/user_provider.dart';
import '../screens/auth/login.dart';
import '../screens/auth/register.dart';
import '../screens/inner_screen/faq_screen.dart';
import '../screens/inner_screen/orders_screen.dart';
import '../screens/inner_screen/wishlist.dart';
import '../services/assets_manager.dart';
import '../services/my_app_functions.dart';
import 'products/size_guide.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({super.key, required this.onShowProducts});
  final VoidCallback onShowProducts;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AccountSession>();
    final user = session.user;
    final staff = session.role == Role.admin || session.role == Role.owner;
    final userModel = context.watch<UserProvider?>()?.getUserModel;
    final imageUrl = userModel?.userEmail == user?.email
        ? userModel?.imageUrl
        : null;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final navigator = Navigator.of(context);

    Widget entry(IconData icon, String title, VoidCallback action) => ListTile(
      leading: Icon(icon, color: primary),
      title: Text(title),
      onTap: () {
        Scaffold.of(context).closeDrawer();
        action();
      },
    );

    return Drawer(
      backgroundColor: theme.colorScheme.surface,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Image.asset(AssetsManager.logo, width: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'CherryWear',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: primary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Zatvori meni',
                      onPressed: () => Scaffold.of(context).closeDrawer(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: user == null
                    ? null
                    : imageUrl != null
                    ? CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(imageUrl),
                      )
                    : FutureBuilder(
                        key: ValueKey(user.email),
                        future: session.photo,
                        builder: (context, snapshot) {
                          final photo = snapshot.data;
                          return CircleAvatar(
                            radius: 24,
                            backgroundImage: photo == null
                                ? null
                                : MemoryImage(photo),
                            child: photo == null
                                ? Icon(Icons.person_outline, color: primary)
                                : null,
                          );
                        },
                      ),
                title: Text(
                  user == null
                      ? 'Dobro došli!'
                      : user.name.isEmpty
                      ? user.email
                      : user.name,
                  style: theme.textTheme.titleMedium?.copyWith(color: primary),
                ),
                subtitle: user != null && user.name.isNotEmpty
                    ? Text(user.email)
                    : null,
              ),
              if (user != null && !staff)
                LoyaltyCard(
                  email: user.email,
                  onTap: (level) {
                    Scaffold.of(context).closeDrawer();
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => LoyaltyScreen(currentLevel: level),
                      ),
                    );
                  },
                ),
              const Divider(),
              if (user == null) ...[
                entry(
                  Icons.login,
                  'Prijavi se',
                  () => session.openAuth(
                    navigator.overlay!.context,
                    const LoginScreen(),
                  ),
                ),
                entry(
                  Icons.person_add_alt,
                  'Registruj se',
                  () => session.openAuth(
                    navigator.overlay!.context,
                    const RegisterScreen(),
                  ),
                ),
              ] else if (staff) ...[
                if (session.canEditProducts)
                  entry(
                    Icons.inventory_2_outlined,
                    'Upravljanje proizvodima',
                    () => navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ManageProducts(),
                      ),
                    ),
                  ),
                if (session.canDeleteBanners)
                  entry(
                    Icons.panorama_outlined,
                    session.role == Role.owner
                        ? 'Brisanje banera'
                        : 'Upravljanje banerima',
                    () => navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ManageBanners(),
                      ),
                    ),
                  ),
                if (session.role == Role.owner)
                  entry(
                    Icons.local_shipping_outlined,
                    'Sve porudžbine',
                    () => navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ManageOrders(),
                      ),
                    ),
                  ),
              ] else ...[
                entry(Icons.edit_outlined, 'Izmeni podatke', () {
                  ScaffoldMessenger.of(context).removeCurrentSnackBar();
                  navigator.push(
                    MaterialPageRoute<void>(
                      builder: (_) => EditAccount(user: user),
                    ),
                  );
                }),
                entry(Icons.favorite_border, 'Favoriti', () async {
                  final browse = await navigator.pushNamed(
                    WishlistScreen.routeName,
                  );
                  if (browse == true && navigator.mounted) onShowProducts();
                }),
                entry(
                  Icons.receipt_long_outlined,
                  'Istorija porudžbina',
                  () => navigator.push(
                    MaterialPageRoute<void>(
                      builder: (_) => OrdersScreen(email: user.email),
                    ),
                  ),
                ),
              ],
              if (!staff) ...[
                entry(Icons.history_rounded, 'Nedavno pregledano', () async {
                  final browse = await navigator.pushNamed(
                    ViewedRecentlyScreen.routeName,
                  );
                  if (browse == true && navigator.mounted) onShowProducts();
                }),
                const Divider(),
                entry(
                  Icons.straighten_rounded,
                  'Vodič za veličine',
                  () => showModalBottomSheet<void>(
                    context: navigator.overlay!.context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => const SizeGuide(),
                  ),
                ),
                entry(
                  Icons.help_outline_rounded,
                  'Česta pitanja',
                  () => navigator.push(
                    MaterialPageRoute<void>(builder: (_) => const FaqScreen()),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.alternate_email, color: primary),
                  title: const Text('Instagram · @cheriiwear'),
                ),
                entry(
                  Icons.info_outline,
                  'O nama',
                  () => showDialog<void>(
                    context: navigator.overlay!.context,
                    builder: (context) => AlertDialog(
                      scrollable: true,
                      title: const Text('O nama'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(AssetsManager.logo, height: 80),
                          const SizedBox(height: 16),
                          const Text(
                            'CherryWear je nastao iz Višnjine želje da kreira odeću u kojoj ćeš se '
                            'osećati lepo i slobodno, od prvog jutarnjeg istezanja do večernje '
                            'šetnje sa drugaricama.\n\n'
                            'Između predavanja i ispita, Višnja je našla vremena za još jednu '
                            'ambiciju – da pokrene svoj brend. U svaki komplet ulaže mnogo truda, '
                            'a najviše uživa u smišljanju sitnih detalja po kojima ćeš ga prepoznati.\n\n'
                            'Jedan od njih joj je posebno drag. Male višnje na tvojim kompletima '
                            'njen su potpis.',
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Zatvori'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (user != null) ...[
                const Divider(),
                entry(
                  Icons.logout,
                  'Odjavi se',
                  () => MyAppFunctions.showErrorOrWarningDialog(
                    context: navigator.overlay!.context,
                    isError: false,
                    title: 'Odjava',
                    subtitle: 'Da li želite da se odjavite?',
                    confirmText: 'Odjavi se',
                    fct: session.logout,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
