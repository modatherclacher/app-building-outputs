import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../store_state.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'store_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.state});

  final StoreState state;

  Widget _cartIcon(IconData icon, int count) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(
            index: state.tabIndex,
            children: [
              StoreScreen(state: state),
              CartScreen(state: state),
              OrdersScreen(state: state),
              AccountScreen(state: state),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: state.tabIndex,
            onDestinationSelected: (index) {
              HapticFeedback.selectionClick();
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              state.selectTab(index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront_rounded),
                label: 'المتجر',
              ),
              NavigationDestination(
                icon: _cartIcon(Icons.shopping_bag_outlined, state.cartCount),
                selectedIcon:
                    _cartIcon(Icons.shopping_bag_rounded, state.cartCount),
                label: 'السلة',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'طلباتي',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'حسابي',
              ),
            ],
          ),
        );
      },
    );
  }
}
