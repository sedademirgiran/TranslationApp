import 'package:entrsozluk/main.dart';
import 'package:entrsozluk/screens/ipa_guide_screen.dart';
import 'package:entrsozluk/screens/sources_screen.dart';
import 'package:entrsozluk/services/audio_service.dart';
import 'package:entrsozluk/services/mock_service.dart';
import 'package:entrsozluk/services/preferences_service.dart';
import 'package:entrsozluk/services/word_api.dart';
import 'package:entrsozluk/state/notebook_provider.dart';
import 'package:entrsozluk/state/search_provider.dart';
import 'package:entrsozluk/state/settings_provider.dart';
import 'package:entrsozluk/widgets/section_label.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulamanın tamamı örnek veriyle (assets/mock) çalıştırılır; backend gerekmez.
Future<void> pumpApp(WidgetTester tester, {String? name = 'Seda', double textScale = 1.0}) async {
  SharedPreferences.setMockInitialValues({'flutter.userName': ?name});
  final prefs = await PreferencesService.create();
  final WordApi api = MockService();
  final settings = SettingsProvider(prefs);

  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(MultiProvider(
    providers: [
      Provider<WordApi>.value(value: api),
      // Ses çalınmadığı sürece oluşturulmaz (lazy); testlerde platform eklentisi gerekmez.
      Provider<AudioService>(create: (_) => AudioService()),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider(create: (_) => SearchProvider(api, settings.defaultDirection)),
      ChangeNotifierProvider(create: (_) => NotebookProvider(api)),
    ],
    child: const EnTrSozlukApp(),
  ));
  await settle(tester);
}

/// Örnek veri dosyaları gerçek dosya okumasıyla yüklenir; testin sahte saati bunu beklemez.
/// Bu yüzden okuma için gerçek zamanda kısa beklemeler yapılıp ekran yeniden çizilir.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 200));
    if (i >= 4 && find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
  }
}

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await settle(tester);
}

void main() {
  // Önceki testte başlayıp tamamlanmamış dosya okumaları önbellekten tekrar verilmesin.
  setUp(() => rootBundle.clear());

  testWidgets('İlk açılış: ad girilince ana sayfa adıyla selamlar', (tester) async {
    await pumpApp(tester, name: null);

    expect(find.text('Sana nasıl hitap edelim?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Ayşe');
    await tester.pump();
    await tester.tap(find.text('Başla'));
    await settle(tester);

    expect(find.textContaining('Ayşe'), findsOneWidget);
    expect(find.text('GÜNÜN KELİMESİ'), findsOneWidget);
    expect(find.text('numerous'), findsOneWidget);
  });

  testWidgets('İngilizce arama kelime detayını açar', (tester) async {
    await pumpApp(tester);

    await search(tester, 'bank');

    expect(find.text('bank'), findsOneWidget);
    expect(find.text('TÜRKÇE KARŞILIKLAR'), findsOneWidget);
    expect(find.textContaining('banka'), findsWidgets);
  });

  testWidgets('Detaydan kaydedilen kelime Defterim\'de görünür', (tester) async {
    await pumpApp(tester);
    await search(tester, 'bank');

    await tester.tap(find.byTooltip('Deftere kaydet'));
    await settle(tester);
    expect(find.byTooltip('Defterden çıkar'), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Defterim'));
    await settle(tester);

    expect(find.text('bank'), findsOneWidget);
  });

  testWidgets('Türkçe arama İngilizce karşılıkları listeler', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('TR → EN'));
    await settle(tester);

    await search(tester, 'kitap');

    expect(find.text('İNGİLİZCE KARŞILIKLAR'), findsOneWidget);
    expect(find.text('book'), findsOneWidget);
  });

  testWidgets('Bulunamayan kelimede açıklayıcı mesaj gösterilir', (tester) async {
    await pumpApp(tester);

    await search(tester, 'qwzx');

    expect(find.textContaining('bulunamadı'), findsOneWidget);
  });

  testWidgets('Büyük yazı boyutunda ana sayfa ve detay taşmaz', (tester) async {
    // Taşma (overflow) olursa Flutter hata fırlatır ve test başarısız olur.
    await pumpApp(tester, textScale: 1.6);
    await search(tester, 'resilient');

    expect(find.text('resilient'), findsWidgets);
  });

  testWidgets('Okunuşa dokununca kelimenin sesleri açıklanır, rehbere geçilir', (tester) async {
    await pumpApp(tester);
    await search(tester, 'bank');

    await tester.tap(find.byIcon(Icons.help_outline));
    await settle(tester);

    expect(find.text('“bank” nasıl okunur?'), findsOneWidget);
    expect(find.textContaining('Türkçede olmayan 2 ses'), findsOneWidget); // æ ve ŋ
    expect(find.text('ŋ'), findsOneWidget);

    // Pencerede bir sese dokununca o sesin ayrıntısı açılır; dinleme kelimeyi değil sesi çalar.
    await tester.tap(find.text('ŋ'));
    await settle(tester);
    expect(find.text('ŋ sesini dinle'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // ayrıntı penceresini kapat
    await settle(tester);

    await tester.tap(find.text('Tüm sesler: Okunuş rehberi'));
    await settle(tester);
    expect(find.text('Okunuş rehberi'), findsOneWidget);
    expect(find.text('Ünlüler'), findsOneWidget); // tablo görünümündeki başlık bandı
  });

  testWidgets('Alt çubuktaki Okunuş sekmesi: tablo, süzgeç ve liste görünümü', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Okunuş'));
    await settle(tester);

    expect(find.textContaining(RegExp(r'^İngilizcenin \d+ sesi$')), findsOneWidget);
    await scrollGuideTo(tester, find.text('ʃ'));
    expect(find.text('ʃ'), findsOneWidget);
    await tester.tap(find.textContaining('Yalnızca Türkçede olmayanlar'));
    await settle(tester);
    expect(find.text('ʃ'), findsNothing);
    await scrollGuideTo(tester, find.text('θ'), up: true);
    expect(find.text('θ'), findsOneWidget);

    // Tablodaki hücreye dokununca sesin ayrıntısı açılır.
    await tester.ensureVisible(find.text('θ'));
    await settle(tester);
    await tester.tap(find.text('θ'));
    await settle(tester);
    expect(find.text('θ sesini dinle'), findsOneWidget);
    expect(find.textContaining('dişlerin arasına'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    await scrollGuideTo(tester, find.text('Liste'), up: true);
    await tester.tap(find.text('Liste'));
    await settle(tester);
    await scrollGuideTo(tester, find.byTooltip('θ sesini dinle'));
    expect(find.text('ÜNSÜZLER'), findsOneWidget);
    expect(find.byTooltip('θ sesini dinle'), findsOneWidget);
  });

  testWidgets('Ana sayfadaki rehber kartı Okunuş sekmesine geçer; büyük yazıda tablo taşmaz', (tester) async {
    await pumpApp(tester, textScale: 1.6);

    await tester.scrollUntilVisible(find.text('Okunuş rehberi'), 200,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('Okunuş rehberi'));
    await settle(tester);

    expect(find.textContaining(RegExp(r'^İngilizcenin \d+ sesi$')), findsOneWidget);
    await scrollGuideTo(tester, find.text('Ünsüzler'));
    expect(find.text('Ünsüzler'), findsOneWidget);
  });

  testWidgets('Günün kelimesinin okunuşuna dokununca sesleri açıklanır', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.help_outline));
    await settle(tester);

    expect(find.text('“numerous” nasıl okunur?'), findsOneWidget);
  });

  testWidgets('Ayarlar › Kaynaklar ve lisanslar: veri kaynakları ve ses kaydı yazarları', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Ayarlar'));
    await settle(tester);
    await tester.tap(find.text('Kaynaklar ve lisanslar'));
    await settle(tester);

    expect(find.text('Free Dictionary API'), findsOneWidget);
    expect(find.text('Wikimedia Commons'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('Peter Isotalo'), 300,
        scrollable: find.descendant(of: find.byType(SourcesScreen), matching: find.byType(Scrollable)).first);
    expect(find.textContaining('Peter Isotalo'), findsOneWidget);
  });

  test('Bölüm başlıkları Türkçe büyük harfe çevrilir', () {
    expect(SectionLabel.upperTr('Günün kelimesi'), 'GÜNÜN KELİMESİ');
    expect(SectionLabel.upperTr('Varsayılan dil yönü'), 'VARSAYILAN DİL YÖNÜ');
  });
}

/// Okunuş rehberi tembel kurulan bir liste; aşağıdaki öğeler ancak kaydırınca oluşur.
Future<void> scrollGuideTo(WidgetTester tester, Finder finder, {bool up = false}) =>
    tester.scrollUntilVisible(finder, up ? -300 : 300,
    scrollable: find.descendant(of: find.byType(IpaGuideScreen), matching: find.byType(Scrollable)).first);
