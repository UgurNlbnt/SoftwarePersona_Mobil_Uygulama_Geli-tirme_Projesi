import 'package:flutter/foundation.dart';
import 'product.dart';

class Cart extends ChangeNotifier {
  final Map<String, ({Product product, int quantity})> _items = {};

  // Aynı numaralı ürün iki farklı serviste bulunabiliyor.
  // Sepet anahtarında ürün numarasının yanında kaynak adını da tutuyorum.
  void add(SourceItem item, [int amount = 1]) {
    if (amount < 1) return;
    final old = _items[item.key];
    _items[item.key] = (
      product: old?.product ?? item.product,
      quantity: (old?.quantity ?? 0) + amount,
    );
    notifyListeners();
  }

  // Son adedi de çıkarınca satırı siliyorum. Olmayan ürüne dokunmuyorum.
  void decrease(String key) {
    final line = _items[key];
    if (line == null) return;
    if (line.quantity == 1) {
      _items.remove(key);
    } else {
      _items[key] = (product: line.product, quantity: line.quantity - 1);
    }
    notifyListeners();
  }

  // Ödeme adımı sadece simülasyon. Onay verilince sepeti boşaltıyorum.
  void clear() {
    _items.clear();
    notifyListeners();
  }

  Iterable<MapEntry<String, ({Product product, int quantity})>> get lines =>
      _items.entries;
  int get count => _items.values.fold(0, (n, line) => n + line.quantity);
  int get total => _items.values.fold(
    0,
    (n, line) => n + line.quantity * line.product.cents,
  );
}

typedef SourceItem = ({String key, Product product});
