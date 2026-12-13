import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart.dart';
import '../widgets/shared.dart';

const searchDecoration = InputDecoration(
  filled: true,
  fillColor: mist,
  prefixIcon: Icon(Icons.search_rounded, color: muted),
  border: OutlineInputBorder(
    borderSide: BorderSide.none,
    borderRadius: BorderRadius.all(Radius.circular(16)),
  ),
  contentPadding: EdgeInsets.symmetric(vertical: 14),
);

class ListArgs {
  const ListArgs(this.items, this.category, this.search);
  final List<SourceItem> items;
  final String? category;
  final bool search;
}

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.args, required this.cart});
  final ListArgs args;
  final Cart cart;

  // Arama ve kategori seçimi sadece bu ekrana ait.
  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final query = TextEditingController();
  late String? category = widget.args.category;

  // Sayfadan çıkınca metin alanını serbest bırakıyorum.
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  // Sonuç çıkmadığında tek dokunuşla tüm listeye geri dönülebiliyor.
  void _reset() => setState(() {
    category = null;
    query.clear();
  });

  // İki filtreyi birlikte uyguluyorum. Arama yapınca seçilen kategori kaybolmuyor.
  @override
  Widget build(BuildContext context) {
    final items = widget.args.items;
    final categories = items.map((e) => e.product.category).toSet();
    final term = searchKey(query.text);
    final filtered = items
        .where(
          (e) =>
              (category == null || e.product.category == category) &&
              searchKey(e.product.name).contains(term),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün listesi'),
        actions: [CartButton(widget.cart)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: TextField(
                controller: query,
                autofocus: widget.args.search,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: searchDecoration.copyWith(
                  hintText: 'Ürün ara',
                  suffixIcon: query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Aramayı temizle',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(query.clear),
                        ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: edge,
              child: Row(
                children: [
                  for (final c in [null, ...categories])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: c == category,
                        label: Text(c ?? 'Tümü'),
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                        selectedColor: blue,
                        backgroundColor: mist,
                        labelStyle: TextStyle(
                          color: c == category ? Colors.white : ink,
                        ),
                        onSelected: (_) => setState(() => category = c),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      category ?? 'Tüm ürünler',
                      style: heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${filtered.length} ürün',
                    style: const TextStyle(color: muted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              color: muted,
                              size: 48,
                            ),
                            const Text('Ürün bulunamadı'),
                            TextButton(
                              onPressed: _reset,
                              child: const Text('Filtreleri temizle'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ProductGrid(filtered, widget.cart),
            ),
          ],
        ),
      ),
    );
  }
}
