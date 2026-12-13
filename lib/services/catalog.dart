import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import '../models/product.dart';

enum Source {
  local('Yerel katalog', null),
  want('WantAPI', 'https://wantapi.com/products.php'),
  fake('Fake Store API', 'https://fakestoreapi.com/products'),
  dummy('DummyJSON', 'https://dummyjson.com/products');

  const Source(this.label, this.url);
  final String label;
  final String? url;
}

// Üç servis de ürün listesini farklı şekilde dönüyor.
// Liste yoksa veya boşsa kullanıcıyı boş bir ekranda bırakmıyorum.
List<Product> parseProducts(String body) {
  final json = jsonDecode(body);
  final rows = json is Map ? (json['data'] ?? json['products']) : json;
  if (rows is! List || rows.isEmpty)
    throw const FormatException('Ürün listesi boş.');
  return rows.map((row) {
    if (row is! Map<String, dynamic>)
      throw const FormatException('Ürün okunamadı.');
    return Product.fromJson(row);
  }).toList();
}

// İlk açılışta internet beklemiyoruz. Canlı katalog seçilirse istek atıyorum.
// Bağlantı uzarsa veya servis hata verirse önceki liste ekranda kalıyor.
Future<List<Product>> loadCatalog(Source source) async {
  if (source == Source.local) {
    return parseProducts(
      await rootBundle.loadString('assets/products.json', cache: false),
    );
  }
  final client = HttpClient();
  try {
    final body = await _download(
      client,
      Uri.parse(source.url!),
    ).timeout(const Duration(seconds: 10));
    return parseProducts(body);
  } finally {
    client.close(force: true);
  }
}

// Hata sayfasını ürün verisi gibi okumamak için önce durum koduna bakıyorum.
Future<String> _download(HttpClient client, Uri url) async {
  final request = await client.getUrl(url);
  request.headers.set(HttpHeaders.acceptHeader, 'application/json');
  final response = await request.close();
  if (response.statusCode != 200)
    throw HttpException('Servis yanıtı ${response.statusCode}');
  return response.transform(utf8.decoder).join();
}
