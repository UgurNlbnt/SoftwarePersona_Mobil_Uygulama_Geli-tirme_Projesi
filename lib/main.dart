import 'package:flutter/material.dart';
import 'models/cart.dart';
import 'screens/home.dart';
import 'screens/products.dart';
import 'screens/detail.dart';
import 'screens/basket.dart';
import 'widgets/shared.dart';

// Her açılışta tek bir sepet oluşturuyorum. Sayfa değişince içindekiler kaybolmuyor.
void main() => runApp(MiniCatalog(cart: Cart()));

class MiniCatalog extends StatelessWidget {
  const MiniCatalog({super.key, required this.cart});
  final Cart cart;

  // Listeye filtre bilgisini, detaya da tıklanan ürünü rota üzerinden gönderiyorum.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Katalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Rubik',
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
        ).copyWith(primary: blue, surface: Colors.white, onSurface: ink),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: ink,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Rubik',
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(44, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Rubik',
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
      home: HomePage(cart: cart),
      routes: {
        '/products': (context) => ProductsPage(
          cart: cart,
          args: ModalRoute.of(context)!.settings.arguments! as ListArgs,
        ),
        '/detail': (context) => DetailPage(
          cart: cart,
          item: ModalRoute.of(context)!.settings.arguments! as SourceItem,
        ),
        '/cart': (context) => BasketPage(cart: cart),
      },
    );
  }
}
