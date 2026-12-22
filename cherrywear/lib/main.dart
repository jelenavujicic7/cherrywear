import 'providers/order_provider.dart';
import 'providers/account_session.dart';
import 'providers/user_provider.dart';
import 'firebase_options.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';

import 'screens/root_screen.dart';

import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/products_provider.dart';
import 'screens/inner_screen/product_details.dart';
import 'screens/inner_screen/wishlist.dart';
import 'screens/inner_screen/view_recently.dart';
import 'providers/viewed_recently_provider.dart';

import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  UserProvider? users;
  if (kIsWeb || defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(options: kIsWeb ? webFirebaseOptions : null);
    users = UserProvider();
  }
  final session = AccountSession(users);
  if (users != null) {
    try {
      final profile = await users.fetchUserInfo();
      if (profile != null) {
        await session.signIn((
          name: profile.userName,
          email: profile.userEmail,
        ));
      }
    } on FirebaseException {
      await users.signOut();
    }
  }
  runApp(
    MyApp(
      prefs: await SharedPreferences.getInstance(),
      session: session,
      users: users,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.prefs, this.session, this.users});
  final AccountSession? session;
  final UserProvider? users;
  final SharedPreferences? prefs;

  @override
  Widget build(BuildContext context) {
    const cherry = Color(0xFF9B1738);
    const blush = Color(0xFFFFF0F3);
    return MultiProvider(
      providers: [
        if (users != null)
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        if (users != null)
          ChangeNotifierProvider<UserProvider>.value(value: users!),
        ChangeNotifierProvider<AccountSession>(
          create: (_) => session ?? AccountSession(),
        ),
        ChangeNotifierProvider(
          create: (context) {
            final products = ProductsProvider(
              context.read<AccountSession>(),
              users == null ? prefs : null,
            );
            if (users != null) {
              products.fetchProducts();
              products.fetchBanners();
            }
            return products;
          },
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ViewedProdProvider(context.read<AccountSession>()),
        ),
        ChangeNotifierProvider(
          create: (context) => CartProvider(context.read<AccountSession>()),
        ),
      ],
      child: MaterialApp(
        routes: {
          ViewedRecentlyScreen.routeName: (_) => const ViewedRecentlyScreen(),
          WishlistScreen.routeName: (_) => const WishlistScreen(),
          ProductDetailsScreen.routeName: (_) => const ProductDetailsScreen(),
        },
        title: 'Cherrywear',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: cherry,
            primary: cherry,
            surface: blush,
          ),
          scaffoldBackgroundColor: blush,
          useMaterial3: true,
        ),
        home: RootScreen(key: RootScreen.navigationKey),
      ),
    );
  }
}
