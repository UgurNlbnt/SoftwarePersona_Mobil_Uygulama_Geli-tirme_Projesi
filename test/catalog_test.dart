import 'package:flutter_test/flutter_test.dart';
import 'package:mini_katalog/services/catalog.dart';
import 'package:mini_katalog/models/product.dart';
import 'package:mini_katalog/models/cart.dart';

// Servislerin örnek yanıtlarını kullanıyorum. Test için internete ihtiyaç yok.
void main() {
  test('WantAPI fiyatındaki binlik ayırıcı ve dolar işareti okunur', () {
    final p = parseProducts(
      r'{"data":[{"id":6,"name":"MacBook Pro","price":"$2,499","specs":{"chip":"M3"}}]}',
    ).single;
    expect(p.cents, 249900);
    expect(p.category, 'Mac');
    expect(p.specs, ['M3']);
    expect(Product.fromJson(p.toJson()).toJson(), p.toJson());
  });
  test('Fake Store listesini ve DummyJSON nesnesini aynı modele çevirir', () {
    final a = parseProducts(
      '[{"id":1,"title":"A","price":9.99,"image":"a.png"}]',
    ).single;
    final b = parseProducts(
      '{"products":[{"id":1,"title":"B","price":19.2,"thumbnail":"b.webp"}]}',
    ).single;
    expect(a.image, 'a.png');
    expect(b.image, 'b.webp');
    final cart = Cart();
    cart.add((key: 'fake-1', product: a), 2);
    cart.add((key: 'dummy-1', product: b));
    expect(cart.lines.length, 2);
    expect(money(cart.total), r'$39.18');
    cart.decrease('fake-1');
    cart.decrease('fake-1');
    cart.decrease('fake-1');
    expect(cart.count, 1);
    expect(cart.total, 1920);
  });
  test('Geçersiz fiyat ya da eksik liste kabul edilmez', () {
    for (final input in [
      '[]',
      '{}',
      '[null]',
      '[{"id":1,"name":"A","price":"?"}]',
      '[{"id":2,"name":"B","price":-5}]',
    ]) {
      expect(() => parseProducts(input), throwsFormatException);
    }
  });
}
