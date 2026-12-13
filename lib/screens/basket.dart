import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../widgets/shared.dart';

class BasketPage extends StatelessWidget {
  const BasketPage({super.key, required this.cart});
  final Cart cart;

  // Yanlışlıkla dokunulursa sepet silinmesin diye önce onay alıyorum.
  // Burada ödeme alınmıyor, sipariş herhangi bir sunucuya da gitmiyor.
  Future<void> _finish(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sepeti onaylıyor musun?'),
        content: Text(
          'Toplam ${money(cart.total)}. Bu bir deneme siparişi. Ödeme alınmayacak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    cart.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Deneme siparişin tamamlandı.')),
    );
  }

  // Adedi değiştirdiğimizde liste ve toplam tutar birlikte güncelleniyor.
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sepetim')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          final lines = cart.lines.toList();
          if (lines.isEmpty)
            return Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 72,
                      color: blue,
                    ),
                    const SizedBox(height: 20),
                    const Text('Sepetin boş', style: heading),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          Navigator.popUntil(context, (route) => route.isFirst),
                      child: const Text('Ürünleri keşfet'),
                    ),
                  ],
                ),
              ),
            );
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: edge,
                  itemCount: lines.length,
                  itemBuilder: (context, index) {
                    final line = lines[index], p = line.value.product;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          SizedBox.square(
                            dimension: 94,
                            child: ProductImage(p),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  money(p.cents * line.value.quantity),
                                  style: const TextStyle(
                                    color: blue,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                StepperButtons(
                                  line.value.quantity,
                                  () => cart.decrease(line.key),
                                  () => cart.add((key: line.key, product: p)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text('Toplam (${cart.count} ürün)')),
                        Text(money(cart.total), style: heading),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _finish(context),
                      child: const Text('Siparişi tamamla'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
