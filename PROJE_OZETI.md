# EN-TR Sözlük — Proje Özeti

## Proje nedir?

**EN-TR Sözlük**, İngilizce ve Türkçe kelimelerin aranabildiği bir mobil sözlük uygulamasıdır.
Aranan kelimenin anlamı, Türkçe karşılığı, okunuşu, sesli telaffuzu, örnek
cümleleri ve eş/zıt anlamlıları gösterilir. Kullanıcı kelimeleri kendi
defterine kaydedebilir ve daha önce baktığı kelimeleri defterindeki geçmişte
tekrar görebilir.

## Temel özellikler

- İngilizce → Türkçe ve Türkçe → İngilizce kelime arama
- İngilizce tanım, Türkçe karşılık ve kelime türü
- Okunuş (IPA) ve insan sesiyle telaffuz (Wikimedia Commons kayıtları)
- Okunuş rehberi (ayrı sekme): 46 IPA sesi takvim benzeri tabloda, Türkçe açıklama ve her sesin gerçek kaydıyla; Türkçede olmayan sesler işaretli
- Örnek cümleler, eş ve zıt anlamlılar
- Defterim: kelimeleri kaydetme ve bakılan kelimelerin geçmişi
- Günün kelimesi (deftere kaydedilebilir)
- Kullanıcıya adıyla hitap (giriş/kayıt yok)

## Kullanılan teknolojiler

| Katman | Teknoloji |
|---|---|
| Mobil uygulama | Flutter + Dart |
| Backend | C# + ASP.NET Core Web API (.NET 10), Clean Architecture, xUnit testleri |
| Veritabanı | SQL Server (Entity Framework Core ile) |
| İletişim | REST API, JSON |
| Sözlük verisi | Free Dictionary API (ücretsiz, anahtarsız) |
| Telaffuz kaydı | Wiktionary sayfasındaki Wikimedia Commons ses kaydı (anahtarsız) |
| Çeviri | Wiktionary (anlama göre ayrılmış karşılıklar) + MyMemory Translation API (çapraz kontrol ve yedek). İkisi de ücretsiz ve anahtarsız |
| Geliştirme araçları | VS Code (Flutter), Visual Studio 2026 (backend), Android SDK + emülatör |
| Versiyon kontrolü | Git + GitHub |

## Çalışma şekli

```text
Flutter uygulaması  →  Backend (ASP.NET Core)  →  Free Dictionary API + Wiktionary/Commons (+ MyMemory)
                              ↕
                         SQL Server
```

Uygulama harici servislere doğrudan bağlanmaz; tüm istekler backend
üzerinden geçer. Backend sözlük, çeviri ve telaffuz kaydı servislerinden gelen verileri
tek bir yanıtta birleştirir.

Aranan her kelimenin detayı veritabanına kaydedilir. Aynı kelime tekrar
arandığında harici servise gidilmez, sonuç doğrudan veritabanından gelir.
Böylece arama hızlanır, servislerin günlük kullanım limiti korunur ve daha
önce aranan kelimeler internet olmadan da görüntülenebilir. Kayıtlar 30
günde bir yenilenir. Defter, geçmiş ve günün kelimesi listesi de
veritabanında tutulur.

## Gereklilikler

**Geliştirme ve çalıştırma için:**

- Windows bilgisayar
- Flutter SDK, Android SDK ve Android emülatörü (Android Studio gerekmez)
- .NET 10 SDK ve Visual Studio 2026 (Community, ücretsiz)
- SQL Server LocalDB
- İnternet bağlantısı (sözlük ve çeviri servisleri için)

**Hesap veya API anahtarı gerekmez.**

## Tercihler ve gerekçeleri

| Tercih | Gerekçe |
|---|---|
| **Android odaklı, iOS'a açık** | Geliştirme ortamı Windows olduğu için testler Android emülatöründe yapılır. Uygulama gerçek Android telefonda da (USB veya Wi-Fi ile) çalışır. Flutter kodu iOS ile ortak olduğundan proje bir Mac'te iOS'ta da çalıştırılabilir. |
| **Yerel çalışma** | Backend, veritabanı ve uygulama aynı bilgisayarda çalışır; sunucu kiralama veya bulut kurulumu gerekmez. |
| **Kullanıcı girişi yok** | Uygulama tek kullanıcılıdır. İlk açılışta yalnızca kullanıcının adı alınır ve hitap için kullanılır. |
| **Anahtarsız servisler** | Kurulum basit kalır ve proje GitHub'da herkese açık yayınlandığında gizlenmesi gereken bir bilgi olmaz. Çeviri kaynakları arayüz arkasında olduğu için Azure AI Translator gibi bir servis yalnızca backend'de değişiklikle eklenebilir. |
| **Çeviride önce Wiktionary** | Makine çeviri belleği tek kelimede yanılabiliyor (ör. book → "rezervasyon", start → "tedavimi"). Wiktionary'de çeviriler editörlerce anlam başına girilir (book → kitap). İki kaynağın uzlaştığı karşılık başa alınır (fast → hızlı). 104 kelimelik ölçümde ana karşılık doğruluğu %86'dan %97'ye çıktı. Hiçbir kaynakta karşılığı olmayan kelimelerde eş anlamlıları çevrilir (glum → umutsuz). |
| **Okunuşu öğreten sözlük** | Sözlükler okunuşu /θɪŋk/ gibi yazıp bırakır; Türkçe konuşan biri θ, æ, ə, ŋ seslerini bu yazıdan çıkaramaz. Uygulama her sesi Türkçe ipucu, örnek ve o sesin gerçek kaydıyla (Wikimedia Commons, açık lisanslı) açıklar, Türkçede olmayan sesleri işaretler. Örnek kelimelerin o sesi gerçekten içerdiği Wiktionary okunuşlarıyla otomatik test edilir. Veri ve kayıtlar uygulamanın içindedir, internet gerekmez. |
| **Backend üzerinden erişim** | Harici servisler değişirse yalnızca backend güncellenir; önbellek sayesinde aynı kelime tekrar arandığında hızlı yanıt verilir. |
| **Clean Architecture** | Backend Domain, Application, Infrastructure ve Api katmanlarına ayrılır; SOLID ilkelerine uygun olarak iş kuralları veritabanından ve harici servislerden bağımsızdır, arayüzler sayesinde test edilebilir ve servis değişikliği tek yerden yapılır. |

## Ekranlar

- Karşılama (ad girişi)
- Ana sayfa (arama, günün kelimesi, okunuş rehberi kartı, son aramalar)
- Sonuç listesi (Türkçe aramada İngilizce karşılıklar)
- Kelime detayı (okunuşa dokununca seslerin Türkçe açıklaması)
- Okunuş (sekme): İngilizcenin 46 sesi takvim benzeri tabloda veya listede; sese dokununca açıklama ve kayıt
- Defterim (kaydedilenler ve geçmiş)
- Ayarlar (ad, tema, dil yönü, geçmişi temizleme; Kaynaklar ve lisanslar; Hakkında)

## Yayın ve sunum

- **GitHub:** Kaynak kod herkese açık yayınlanır. README'de kurulum adımları, ekran görüntüleri ve veri kaynakları yer alır.
- **Sunum:** Ekranlar slaytlarda telefon çerçeveli ekran görüntüleriyle tanıtılır, ardından uygulama Android emülatöründe canlı gösterilir.

## Veri kaynakları

- Free Dictionary API — <https://dictionaryapi.dev/> (veriler Wiktionary kaynaklı, CC BY-SA)
- Wiktionary — <https://en.wiktionary.org/> (Türkçe–İngilizce çeviriler, CC BY-SA)
- MyMemory Translation API — <https://mymemory.translated.net/> (çapraz kontrol ve yedek)
- Wikimedia Commons — <https://commons.wikimedia.org/> (kelimelerin telaffuz kayıtları, çoğu CC BY-SA; okunuş rehberindeki ses kayıtları, CC BY-SA 3.0, CC0, kamu malı)

Uygulamada kaynaklar ve kayıtların yazarları Ayarlar › Kaynaklar ve lisanslar sayfasında gösterilir.
