import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../services/catalog.dart';
import '../widgets/shared.dart';
import 'products.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.cart});
  final Cart cart;

  // Seçilen kaynağı ve listeyi ana sayfada saklıyorum.
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Source source = Source.local;
  List<SourceItem> items = [];
  bool loading = true;

  // Uygulama açılır açılmaz paket içindeki ürünleri okuyorum.
  @override
  void initState() {
    super.initState();
    _load(Source.local);
  }

  // Kaynağı ancak yeni liste hazır olduğunda değiştiriyorum.
  // Böylece internet giderse kullanıcı elindeki ürünlere bakmaya devam edebiliyor.
  Future<void> _load(Source selected) async {
    setState(() => loading = true);
    try {
      final products = await loadCatalog(selected);
      if (!mounted) return;
      setState(() {
        source = selected;
        items = [
          for (final p in products)
            (
              key:
                  '${source == Source.local ? Source.want.name : source.name}-${p.id}',
              product: p,
            ),
        ];
      });
    } on Exception {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${selected.label} yüklenemedi. Tekrar deneyebilirsin.',
            ),
            action: SnackBarAction(
              label: 'Tekrar dene',
              onPressed: () {
                if (!loading) _load(selected);
              },
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Aramadan gelindiyse klavyeyi açıyorum. Kategoriye dokunulduysa filtre hazır geliyor.
  void _openList({String? category, bool search = false}) {
    Navigator.pushNamed(
      context,
      '/products',
      arguments: ListArgs(items, category, search),
    );
  }

  // Kategorileri eldeki veriden çıkarıyorum. Bir serviste tablet yoksa düğmesi de çıkmıyor.
  @override
  Widget build(BuildContext context) {
    final categories = items.map((i) => i.product.category).toSet();
    final size = ((MediaQuery.sizeOf(context).width - 40 - 50) / 6).clamp(
      52.0,
      64.0,
    );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.grid_view_rounded, color: blue, size: 26),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Mini Katalog',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(letterSpacing: -.7),
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<Source>(
            tooltip: 'Katalog kaynağı',
            enabled: !loading,
            icon: const Icon(Icons.tune_rounded),
            onSelected: _load,
            itemBuilder: (_) => [
              for (final s in Source.values)
                CheckedPopupMenuItem(
                  value: s,
                  checked: source == s,
                  child: Text(s.label),
                ),
            ],
          ),
          CartButton(widget.cart),
        ],
      ),
      body: SafeArea(
        top: false,
        child: items.isEmpty
            ? Center(
                child: loading
                    ? const CircularProgressIndicator()
                    : FilledButton(
                        onPressed: () => _load(Source.local),
                        child: const Text('Tekrar dene'),
                      ),
              )
            : ListView(
                children: [
                  if (loading) const LinearProgressIndicator(),
                  Padding(
                    padding: edge,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          'Keşfet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 34,
                            letterSpacing: -1.3,
                          ),
                        ),
                        const SizedBox(height: 14),
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openList(search: true),
                          child: const InputDecorator(
                            decoration: searchDecoration,
                            child: Text(
                              'Ürün ara',
                              style: TextStyle(fontSize: 16, color: muted),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _Banner(
                          items.firstWhere(
                            (i) =>
                                i.product.id == '6' && source == Source.local,
                            orElse: () => items.first,
                          ),
                          source,
                          items,
                        ),
                        const SizedBox(height: 24),
                        const Text('Kategoriler', style: heading),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: edge,
                    child: Row(
                      children: [
                        for (final c in categories)
                          Padding(
                            padding: EdgeInsets.only(
                              right: c == categories.last ? 0 : 10,
                            ),
                            child: InkWell(
                              onTap: () => _openList(category: c),
                              borderRadius: BorderRadius.circular(16),
                              child: Column(
                                children: [
                                  Container(
                                    width: size,
                                    height: size,
                                    decoration: BoxDecoration(
                                      color: const Color(0xffedf2ff),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Icon(
                                      _icon(c),
                                      color: blue,
                                      size: 27,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    c,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Öne çıkanlar', style: heading),
                        ),
                        TextButton.icon(
                          onPressed: () => _openList(),
                          label: const Text('Tümünü gör'),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ProductGrid(
                    items.take(4).toList(),
                    widget.cart,
                    preview: true,
                  ),
                ],
              ),
      ),
    );
  }

  // Dış servisten yeni bir kategori gelirse genel kategori simgesini kullanıyorum.
  IconData _icon(String category) => switch (category) {
    'Ses' => Icons.headphones_rounded,
    'Telefon' => Icons.phone_iphone_rounded,
    'Saat' => Icons.watch_outlined,
    'Mac' => Icons.laptop_mac_rounded,
    'Tablet' => Icons.tablet_mac_rounded,
    _ => Icons.category_outlined,
  };
}

class _Banner extends StatelessWidget {
  const _Banner(this.item, this.source, this.items);
  final List<SourceItem> items;
  final SourceItem item;
  final Source source;

  // Canlı banner gelmezse ilk ürünün görseliyle devam ediyorum.
  @override
  Widget build(BuildContext context) {
    if (source == Source.want)
      return InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          '/products',
          arguments: ListArgs(items, null, false),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.network(
            'https://wantapi.com/assets/banner.png',
            width: double.infinity,
            fit: BoxFit.fitWidth,
            errorBuilder: (_, error, trace) => _feature(context),
          ),
        ),
      );
    return _feature(context);
  }

  // Görselin soluna koyu bir geçiş ekledim. Açık renkli fotoğrafta da yazı okunuyor.
  Widget _feature(BuildContext context) => InkWell(
    onTap: () => Navigator.pushNamed(context, '/detail', arguments: item),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 174,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xff101727)),
            Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: .56,
                child: ProductImage(item.product, radius: 0),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff101727),
                    Color(0xff101727),
                    Color(0x00101727),
                  ],
                  stops: [0, .37, .72],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HAFTANIN SEÇİMİ',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.4,
                      color: Color(0xffb5c8ff),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FractionallySizedBox(
                    widthFactor: .72,
                    child: Text(
                      source == Source.local
                          ? 'MacBook Pro'
                          : item.product.name,
                      maxLines: source == Source.local ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        height: 1.08,
                        fontSize: 23,
                        letterSpacing: -.7,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      textScaler: MediaQuery.textScalerOf(
                        context,
                      ).clamp(maxScaleFactor: 1.12),
                    ),
                  ),
                  if (source == Source.local)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        '16 inç  ·  M3 Max',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'İncele',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 17),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
