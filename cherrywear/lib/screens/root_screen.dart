import 'package:flutter/material.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'products_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  late final List<Widget> screens;
  int currentScreen = 0;
  late final PageController controller;

  @override
  void initState() {
    super.initState();
    screens = [
      HomeScreen(onShowProducts: () => _selectScreen(1)),
      const ProductsScreen(),
      const SearchScreen(),
      const CartScreen(),
      const ProfileScreen(),
    ];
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
        children: screens,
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
            selectedIcon: Icon(Icons.grid_view_rounded),
            icon: Icon(Icons.grid_view_outlined),
            label: 'Proizvodi',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.search_rounded),
            icon: Icon(Icons.search_outlined),
            label: 'Pretraga',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.shopping_bag_rounded),
            icon: Icon(Icons.shopping_bag_outlined),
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

