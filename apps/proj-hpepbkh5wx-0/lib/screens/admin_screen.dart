import 'package:flutter/material.dart';

import '../store_state.dart';
import 'admin_bots_tab.dart';
import 'admin_orders_tab.dart';
import 'admin_overview_tab.dart';
import 'admin_products_tab.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key, required this.state});

  final StoreState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 4,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('لوحة التحكم'),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 15,
                            color: scheme.onTertiaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'المالك',
                            style: TextStyle(
                              color: scheme.onTertiaryContainer,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              bottom: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelPadding: EdgeInsets.symmetric(horizontal: 12),
                tabs: [
                  Tab(text: 'نظرة عامة'),
                  Tab(text: 'الطلبات'),
                  Tab(text: 'المنتجات'),
                  Tab(text: 'البوتات'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                AdminOverviewTab(state: state),
                AdminOrdersTab(state: state),
                AdminProductsTab(state: state),
                AdminBotsTab(state: state),
              ],
            ),
          );
        },
      ),
    );
  }
}
