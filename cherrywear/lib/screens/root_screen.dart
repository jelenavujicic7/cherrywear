import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import 'cart/cart_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  String initialCategory = 'Sve';
  int currentScreen = 0;
  late final PageController controller;

  @override
  void initState() {
    super.initState();
    controller = PageController(initialPage: currentScreen);
  }

  void _selectScreen(int index) {
    setState(() => currentScreen = index);
    controller.jumpToPage(index);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        physics: const NeverScrollableScrollPhysics(),
        controller: controller,
        children: [
          HomeScreen(
            onSelectCategory: (category) {
              initialCategory = category;
              _selectScreen(1);
            },
          ),
          SearchScreen(
            key: ValueKey(initialCategory),
            initialCategory: initialCategory,
          ),
          CartScreen(onShowProducts: () => _selectScreen(1)),
          ProfileScreen(onShowProducts: () => _selectScreen(1)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentScreen,
        backgroundColor: const Color(0xFFFFE4EB),
        indicatorColor: const Color(0xFFF7C5D3),
        elevation: 8,
        height: kBottomNavigationBarHeight,
        onDestinationSelected: _selectScreen,
        destinations: const [
          NavigationDestination(
            selectedIcon: Icon(Icons.home_rounded),
            icon: Icon(Icons.home_outlined),
            label: 'Početna',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.search_rounded),
            icon: Icon(Icons.search_outlined),
            label: 'Pretraga',
          ),
          NavigationDestination(
            selectedIcon: _CartIcon(Icons.shopping_bag_rounded),
            icon: _CartIcon(Icons.shopping_bag_outlined),
            label: 'Korpa',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.person_rounded),
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _CartIcon extends StatelessWidget {
  const _CartIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartProvider, int>((cart) => cart.getQty());
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: Icon(icon),
    );
  }
}
