class Product {
  final String id, name, category, description, image;
  final int cents;
  final List<String> specs;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.cents,
    required this.specs,
  });

  // Fiyat bazen sayı, bazen de "$2,499" şeklinde geliyor.
  // Okuyamadığım fiyatı sıfır kabul edersem sepet yanlış çıkar. O yüzden hata veriyorum.
  factory Product.fromJson(Map<String, dynamic> json) {
    final raw = json['price']
        .toString()
        .replaceAll(RegExp(r'[\$,]'), '')
        .trim();
    final price = double.tryParse(raw);
    final name = (json['name'] ?? json['title'] ?? '').toString().trim();
    if (json['id'] == null ||
        name.isEmpty ||
        price == null ||
        !price.isFinite ||
        price < 0) {
      throw const FormatException('Ürün adı, numarası veya fiyatı geçersiz.');
    }
    final features = json['specs'];
    return Product(
      id: json['id'].toString(),
      name: name,
      category: json['category']?.toString() ?? _category(name),
      description:
          json['description']?.toString() ??
          'Bu ürün için açıklama bulunmuyor.',
      image: (json['thumbnail'] ?? json['image'] ?? '').toString(),
      cents: (price * 100).round(),
      specs: switch (features) {
        Map map => map.values.map((e) => e.toString()).toList(),
        List list => list.map((e) => e.toString()).toList(),
        _ => [if (json['brand'] != null) json['brand'].toString()],
      },
    );
  }

  // WantAPI kategori göndermiyor. Ürün ailesini adından buluyorum.
  static String _category(String name) {
    if (name.startsWith('iPhone')) return 'Telefon';
    if (name.startsWith('iPad')) return 'Tablet';
    if (name.contains('Mac')) return 'Mac';
    if (name.contains('Watch')) return 'Saat';
    if (name.contains('Pod')) return 'Ses';
    return 'Diğer';
  }

  // Ürünü tekrar JSON olarak yazarken fiyatı dolara çeviriyorum.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'description': description,
    'image': image,
    'price': cents / 100,
    'specs': specs,
  };
}

// Tam dolarlarda gereksiz iki sıfırı göstermiyorum.
String money(int cents) =>
    '\$${(cents / 100).toStringAsFixed(cents % 100 == 0 ? 0 : 2)}';

// "SES" ve "ses" gibi, "saat" ve "SAAT" de aynı sonucu versin.
String searchKey(String text) =>
    text.trim().replaceAll('İ', 'i').toLowerCase().replaceAll('ı', 'i');
