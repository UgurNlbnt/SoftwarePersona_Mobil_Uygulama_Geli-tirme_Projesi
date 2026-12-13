import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_katalog/main.dart';
import 'package:mini_katalog/models/cart.dart';
import 'package:mini_katalog/services/catalog.dart';

// Her senaryoda uygulamayı temiz bir sepet ve telefon boyutunda açıyorum.
Future<Cart> start(WidgetTester tester, {double width = 390}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 850);
  addTearDown(tester.view.reset);
  final cart = Cart();
  await tester.pumpWidget(MiniCatalog(cart: cart));
  await tester.pumpAndSettle();
  expect(find.text('Keşfet'), findsOneWidget);
  return cart;
}

// Tıklamadan sonra geçiş animasyonu bitsin ki bir sonraki kontrol erken çalışmasın.
Future<void> tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).first);
  await tester.pumpAndSettle();
}

// Kullanıcının ana sayfadan sepete kadar izlediği yolu kontrol ediyorum.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Yirmi yerel ürünün numarası benzersiz ve fotoğrafları paket içinde',
    () async {
      final products = await loadCatalog(Source.local);
      expect(products.map((p) => p.id).toSet().length, 20);
      for (final p in products) {
        expect((await rootBundle.load(p.image)).lengthInBytes, greaterThan(0));
      }
    },
  );
  testWidgets('Kategori ve arama birlikte çalışır, boş sonuçtan geri dönülür', (
    tester,
  ) async {
    await start(tester, width: 320);
    await tap(tester, 'Ses');
    expect(find.text('4 ürün'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  AIRPODS  ');
    await tester.pumpAndSettle();
    expect(find.text('2 ürün'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'iPhone');
    await tester.pumpAndSettle();
    expect(find.text('Ürün bulunamadı'), findsOneWidget);
    await tap(tester, 'Filtreleri temizle');
    expect(find.text('20 ürün'), findsOneWidget);
  });
  testWidgets('Ürün detayı, adet değişimi, vazgeçme ve sipariş onayı', (
    tester,
  ) async {
    final cart = await start(tester);
    await tap(tester, 'Tümünü gör');
    await tap(tester, 'AirPods Max');
    expect(find.text('Ürün detayı'), findsOneWidget);
    await tester.tap(find.byTooltip('Artır'));
    await tester.pumpAndSettle();
    await tap(tester, 'Sepete ekle');
    await tap(tester, 'Sepete git');
    expect(cart.total, 109800);
    await tester.tap(find.byTooltip('Azalt'));
    await tester.pumpAndSettle();
    expect(cart.total, 54900);
    await tap(tester, 'Siparişi tamamla');
    await tap(tester, 'Vazgeç');
    expect(cart.count, 1);
    await tap(tester, 'Siparişi tamamla');
    await tap(tester, 'Onayla');
    expect(find.text('Sepetin boş'), findsOneWidget);
    expect(cart.total, 0);
    await tap(tester, 'Ürünleri keşfet');
    expect(find.text('Keşfet'), findsOneWidget);
  });
  testWidgets('Karttan iki ekleme tek satırda birleşir, son adet silinir', (
    tester,
  ) async {
    final cart = await start(tester);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('AirPods Max sepete ekle'));
      await tester.pumpAndSettle();
    }
    expect(cart.lines.length, 1);
    expect(cart.count, 2);
    await tester.tap(find.byTooltip('Sepetim'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Azalt'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Sepetin boş'), findsOneWidget);
  });
}
