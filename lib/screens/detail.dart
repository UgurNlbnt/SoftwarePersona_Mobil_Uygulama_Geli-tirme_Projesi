import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../widgets/shared.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item, required this.cart});
  final SourceItem item;
  final Cart cart;

  // Adedi her ürün için baştan seçiyoruz.
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int quantity = 1;

  // Ürünü yeniden indirmiyorum. Listede seçtiğimiz ürünün bilgileri zaten elimizde.
  @override
  Widget build(BuildContext context) {
    final product = widget.item.product;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün detayı'),
        actions: [CartButton(widget.cart)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AspectRatio(
                  aspectRatio: 1.08,
                  child: ProductImage(product, radius: 24),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              product.category,
              style: const TextStyle(color: blue, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -.9,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  money(product.cents),
                  style: const TextStyle(
                    fontSize: 22,
                    color: blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              product.description,
              style: const TextStyle(height: 1.55, color: muted, fontSize: 15),
            ),
            if (product.specs.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text(
                'Öne çıkan özellikler',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final feature in product.specs)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 9,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: mist,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        feature,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Row(
            children: [
              StepperButtons(
                quantity,
                quantity == 1 ? null : () => setState(() => quantity--),
                () => setState(() => quantity++),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      addToCart(context, widget.cart, widget.item, quantity),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('Sepete ekle', textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
