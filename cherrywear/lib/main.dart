import 'providers/account_session.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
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
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp();
  }
  runApp(MyApp(prefs: await SharedPreferences.getInstance()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.prefs});
  final SharedPreferences? prefs;

  @override
  Widget build(BuildContext context) {
    const cherry = Color(0xFF9B1738);
    const blush = Color(0xFFFFF0F3);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AccountSession()),
        ChangeNotifierProvider(
          create: (context) =>
              ProductsProvider(context.read<AccountSession>(), prefs),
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
