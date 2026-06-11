import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../shared/widgets/bottom_navigation.dart';
import 'buyer_home_page.dart';
import 'buyer_cart_page.dart';
import 'buyer_orders_page.dart';
import 'buyer_profile_page.dart';

class BuyerMainPage extends HookConsumerWidget {
  const BuyerMainPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx = useState(0);
    final prevIdx = useRef(0);
    final cartCount = ref.watch(cartCountProvider);

    // Invalidar catálogo al volver al tab Home desde cualquier otro tab
    useEffect(() {
      final isReturningToHome = idx.value == 0 && prevIdx.value != 0;
      prevIdx.value = idx.value;
      if (isReturningToHome) {
        ref.invalidate(buyerCategoriasProvider);
        ref.invalidate(buyerTiendasProvider);
        ref.invalidate(buyerProductosProvider);
      }
      return null;
    }, [idx.value]);

    const pages = [
      BuyerHomePage(),
      BuyerCartPage(),
      BuyerOrdersPage(),
      BuyerProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: idx.value, children: pages),
      bottomNavigationBar: BuyerBottomNavigation(
        currentIndex: idx.value,
        onTap: (i) => idx.value = i,
        cartCount: cartCount,
      ),
    );
  }
}
