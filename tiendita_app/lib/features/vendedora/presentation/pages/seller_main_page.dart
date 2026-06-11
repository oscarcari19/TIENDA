import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../shared/widgets/bottom_navigation.dart';
import 'seller_dashboard_page.dart';
import 'seller_products_page.dart';
import 'seller_orders_page.dart';
import 'seller_profile_page.dart';

class SellerMainPage extends ConsumerWidget {
  const SellerMainPage({super.key});

  static const _pages = [
    SellerDashboardPage(),
    SellerProductsPage(),
    SellerOrdersPage(),
    SellerProfilePage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx = ref.watch(sellerTabProvider);
    return Scaffold(
      body: IndexedStack(index: idx, children: _pages),
      bottomNavigationBar: SellerBottomNavigation(
        currentIndex: idx,
        onTap: (i) => ref.read(sellerTabProvider.notifier).state = i,
      ),
    );
  }
}
