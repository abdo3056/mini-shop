import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/mock_auth_repository.dart';
import 'ui/cart/cart_view_model.dart';
import 'ui/login/login_view.dart';
import 'ui/products/products_view.dart';

void main() {
  runApp(const MiniShopApp());
}

class MiniShopApp extends StatelessWidget {
  const MiniShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The cart lives above MaterialApp, so every route (Products, Details,
    // Cart, Checkout) reads the same instance. Add a product in Details and
    // the badge in the Products AppBar updates immediately.
    return ChangeNotifierProvider<CartViewModel>(
      create: (BuildContext context) => CartViewModel(),
      child: MaterialApp(
        title: 'Mini Shop',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _StartGate(),
      ),
    );
  }
}

class _StartGate extends StatefulWidget {
  const _StartGate();

  @override
  State<_StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<_StartGate> {
  late final Future<String?> _savedToken = MockAuthRepository().getToken();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _savedToken,
      builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final bool signedIn = (snapshot.data ?? '').isNotEmpty;
        return signedIn ? const ProductsView() : const LoginView();
      },
    );
  }
}
