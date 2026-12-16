import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/home_drawer.dart';
import 'cart/cart_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  static final navigationKey = GlobalKey<_RootScreenState>();

  static void openCart() {
    final root = navigationKey.currentState;
    if (root == null) return;
    Navigator.of(root.context).popUntil((route) => route.isFirst);
    root._selectScreen(2);
  }

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  SearchScreen searchScreen = const SearchScreen();
  int currentScreen = 0;
  late final PageController controller;

  @override
  void initState() {
    super.initState();
    controller = PageController(initialPage: currentScreen);
  }

  void _selectScreen(int index, {String category = 'Sve'}) {
    setState(() {
      if (index == 1) {
        searchScreen = SearchScreen(
          key: UniqueKey(),
          initialCategory: category,
        );
      }
      currentScreen = index;
    });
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
      drawer: HomeDrawer(onShowProducts: () => _selectScreen(1)),
      body: PageView(
        physics: const NeverScrollableScrollPhysics(),
        controller: controller,
        children: [
          HomeScreen(
            onSelectCategory: (category) =>
                _selectScreen(1, category: category),
          ),
          searchScreen,
          CartScreen(onShowProducts: () => _selectScreen(1)),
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
