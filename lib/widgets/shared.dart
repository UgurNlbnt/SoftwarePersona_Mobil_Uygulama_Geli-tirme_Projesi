import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';

const ink = Color(0xff131d32),
    blue = Color(0xff2454e6),
    muted = Color(0xff59667c),
    mist = Color(0xfff3f5f9);
const heading = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 21,
  letterSpacing: -.6,
);
const edge = EdgeInsets.symmetric(horizontal: 20);

class CartButton extends StatelessWidget {
  const CartButton(this.cart, {super.key});
  final Cart cart;

  // Rozette farklı ürün sayısını değil, sepetteki toplam adedi gösteriyorum.
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 10),
    child: IconButton(
      tooltip: 'Sepetim',
      onPressed: () => Navigator.pushNamed(context, '/cart'),
      icon: ListenableBuilder(
        listenable: cart,
        builder: (_, child) => Badge.count(
          count: cart.count,
          backgroundColor: blue,
          isLabelVisible: cart.count > 0,
          child: child,
        ),
        child: const Icon(Icons.shopping_bag_outlined, size: 27),
      ),
    ),
  );
}

class ProductImage extends StatelessWidget {
  const ProductImage(this.product, {super.key, this.radius = 18});
  final Product product;
  final double radius;

  // Fotoğraf yüklenemezse kartın boyutunu bozmadan bir simge gösteriyorum.
  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext context, Object error, StackTrace? trace) =>
        const Center(
          child: Icon(Icons.image_not_supported_outlined, color: muted),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: mist,
        child: SizedBox.expand(
          child: product.image.startsWith('assets/')
              ? Image.asset(
                  product.image,
                  fit: BoxFit.cover,
                  errorBuilder: fallback,
                )
              : Image.network(
                  product.image,
                  fit: BoxFit.contain,
                  errorBuilder: fallback,
                ),
        ),
      ),
    );
  }
}

// Detaydan ekledikten sonra kullanıcı isterse doğrudan sepete geçebilir.
void addToCart(
  BuildContext context,
  Cart cart,
  SourceItem item, [
  int amount = 1,
]) {
  cart.add(item, amount);
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        content: Text('$amount adet ${item.product.name} sepete eklendi.'),
        action: SnackBarAction(
          label: 'Sepete git',
          onPressed: () => Navigator.pushNamed(context, '/cart'),
        ),
      ),
    );
}

class ProductGrid extends StatelessWidget {
  const ProductGrid(this.items, this.cart, {super.key, this.preview = false});
  final List<SourceItem> items;
  final Cart cart;
  final bool preview;

  // Telefonlarda iki, daha geniş ekranlarda en fazla dört sütun kullanıyorum.
  // Ana sayfadaki kısa listeyi ayrıca kaydırmaya gerek yok.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final columns = (box.maxWidth / (160 * scale.clamp(1, 1.5)))
          .floor()
          .clamp(box.maxWidth < 320 || scale > 1.4 ? 1 : 2, 4);
      final width = (box.maxWidth - 40 - 14 * (columns - 1)) / columns;
      return GridView.builder(
        shrinkWrap: preview,
        physics: preview ? const NeverScrollableScrollPhysics() : null,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 14,
          mainAxisSpacing: 16,
          mainAxisExtent: width + 12 + 58 * scale,
        ),
        itemBuilder: (context, index) {
          final item = items[index], product = item.product;
          return Card(
            margin: EdgeInsets.zero,
            color: Colors.white,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () =>
                  Navigator.pushNamed(context, '/detail', arguments: item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: width,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ProductImage(product),
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: ink,
                              iconSize: 22,
                              minimumSize: const Size.square(36),
                              padding: EdgeInsets.zero,
                            ),
                            tooltip: '${product.name} sepete ekle',
                            onPressed: () => cart.add(item),
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    money(product.cents),
                    style: const TextStyle(
                      fontSize: 16,
                      color: blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class StepperButtons extends StatelessWidget {
  const StepperButtons(this.count, this.minus, this.plus, {super.key});
  final int count;
  final VoidCallback? minus;
  final VoidCallback plus;

  // Detayda bir adedin altına inmiyorum. Sepetteyse son ürün de çıkarılabilir.
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: mist,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Azalt',
          onPressed: minus,
          icon: const Icon(Icons.remove_rounded, size: 20),
        ),
        Text(
          '$count',
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
        ),
        IconButton(
          tooltip: 'Artır',
          onPressed: plus,
          icon: const Icon(Icons.add_rounded, size: 20),
        ),
      ],
    ),
  );
}
