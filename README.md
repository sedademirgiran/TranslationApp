# EN-TR Sözlük

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![.NET 10](https://img.shields.io/badge/.NET%2010-512BD4?logo=dotnet&logoColor=white)
![C#](https://img.shields.io/badge/C%23-239120?logo=sharp&logoColor=white)
![ASP.NET Core](https://img.shields.io/badge/ASP.NET%20Core%20Web%20API-512BD4?logo=dotnet&logoColor=white)
![EF Core](https://img.shields.io/badge/Entity%20Framework%20Core-512BD4?logo=dotnet&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server%20LocalDB-CC2927?logo=microsoftsqlserver&logoColor=white)
![Swagger](https://img.shields.io/badge/Swagger-85EA2D?logo=swagger&logoColor=black)
![xUnit](https://img.shields.io/badge/xUnit-5C2D91)
![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)
![License: MIT](https://img.shields.io/badge/Lisans-MIT-yellow)

| Katman | Kullanılan teknolojiler |
|---|---|
| Mobil uygulama | Flutter, Dart, Provider (durum yönetimi), Material 3 |
| Backend | C#, ASP.NET Core Web API (.NET 10), Clean Architecture |
| Veritabanı | SQL Server LocalDB, Entity Framework Core (code-first, migrations) |
| API ve test | REST/JSON, Swagger (OpenAPI), xUnit |
| Harici servisler | Free Dictionary API, Wiktionary, Wikimedia Commons, MyMemory |
| Araçlar | Visual Studio 2026, VS Code, Git, GitHub |

İngilizce–Türkçe sözlük ve kelime öğrenme uygulaması. Aranan kelimenin Türkçe
karşılıkları, İngilizce tanımları, okunuşu, sesli telaffuzu, örnek cümleleri ve
eş/zıt anlamlıları tek ekranda gösterilir. Kelimeler deftere kaydedilir, bakılan
her kelime geçmişte tutulur. Okunuş rehberi, IPA sembollerinin Türkçe konuşanlar için nasıl
okunduğunu açıklar.

## Özellikler

- İngilizce → Türkçe ve Türkçe → İngilizce arama
- Anlama göre sıralanmış Türkçe karşılıklar (book → **kitap**, yer ayırma, albüm…)
- İngilizce tanımlar, örnek cümleler, eş ve zıt anlamlılar (dokununca o kelimeye gidilir)
- Okunuş (IPA) ve insan sesiyle telaffuz (Wiktionary/Wikimedia Commons kaydı); kaydı olmayan kelimede cihazın metin okuma motoru
- **Okunuş rehberi (alt çubukta "Okunuş" sekmesi):** İngilizcenin 46 sesi takvim benzeri bir tabloda,
  Türkçe ipuçları ve her sesin gerçek kaydıyla (θ, æ, ə, ŋ nasıl okunur?). Dinle düğmesi yalnızca sesi
  çalar, kelimeyi değil. Kelime detayında ve günün kelimesinde okunuşa dokununca o kelimenin sesleri
  tek tek açıklanır
- Günün kelimesi (365 kelimelik B1–C1 listesinden)
- Defterim: kaydedilen kelimeler ve bakılan kelimelerin geçmişi
- Açık ve koyu tema, "klasik sözlük" görünümü (serif başlıklar, krem zemin); logo /ə/ (şva)
- Ayarlar › Kaynaklar ve lisanslar: veri, ses kaydı ve yazı tipi kaynakları, kayıtların yazarları
- Giriş/kayıt yok: ilk açılışta yalnızca kullanıcının adı sorulur, adı cihazdan çıkmaz

## Mimari

```text
Flutter uygulaması  →  ASP.NET Core Web API  →  Free Dictionary API + Wiktionary/Commons (+ MyMemory)
                              ↕
                       SQL Server (LocalDB)
```

- **Mobil:** Flutter (Android öncelikli, iOS ve web ile ortak kod), Provider ile durum yönetimi.
- **Backend:** .NET 10, Clean Architecture (Domain, Application, Infrastructure, Api), EF Core, xUnit.
- **Önbellek:** Aranan her kelime veritabanına kaydedilir; aynı kelime tekrar arandığında harici
  servise gidilmez. Servise ulaşılamazsa daha önce kaydedilen bilgi gösterilir.
- **Çeviri:** Wiktionary'deki anlam başına girilmiş karşılıklar birincil kaynaktır. MyMemory ile
  çapraz kontrol yapılır; iki kaynağın uzlaştığı karşılık başa alınır, Wiktionary'de karşılık
  yoksa MyMemory kullanılır.

## Hızlı başlangıç

Gerekenler (proje bu sürümlerle geliştirildi ve test edildi):

| Araç | Sürüm | Not |
|---|---|---|
| Flutter SDK | **3.50 veya üstü** (Dart 3.14.2+) | Daha eski Flutter `pub get` sırasında "SDK version" hatası verir; `flutter upgrade` ile güncellenir |
| .NET SDK | **10.0** | `dotnet --version` 10.0.x göstermeli |
| SQL Server LocalDB | 2019 veya üstü | Visual Studio kurulumundaki "Veri depolama ve işleme" iş yüküyle ya da SQL Server Express kurulumuyla gelir |
| Android SDK | Platform 36 | Emülatör veya USB hata ayıklaması açık bir telefon |
| Java JDK | 17 veya üstü | Android derlemesi için (Android Studio'nun JDK'sı da olur) |

API anahtarı veya hesap gerekmez. Kontrol için: `flutter doctor`, `dotnet --version`, `sqllocaldb info`.

```powershell
# 1) Backend (veritabanı ilk açılışta otomatik oluşturulur)
cd backend
dotnet run --project DictionaryApi.Api          # http://localhost:5000/swagger

# 2) Mobil uygulama (emülatör açıkken)
cd mobile_app
flutter pub get
flutter run
```

- Backend olmadan örnek veriyle: `flutter run --dart-define=USE_MOCK=true`
- Tarayıcıda: `flutter run -d web-server --release --web-port 8080` → `http://localhost:8080`
- Gerçek telefonda (USB): `adb reverse tcp:5000 tcp:5000` ve
  `flutter run --dart-define=API_BASE_URL=http://localhost:5000`

Kurulumun ayrıntıları, Wi-Fi ile telefonda çalıştırma ve sık kullanılan komutlar:
[`KURULUM.md`](KURULUM.md).

**Sık karşılaşılan sorunlar**

- *Backend açılmıyor, veritabanına bağlanamıyor:* `sqllocaldb start MSSQLLocalDB` ile LocalDB başlatılır.
  LocalDB yoksa `backend/DictionaryApi.Api/appsettings.json` içindeki bağlantı dizesi kurulu SQL Server'a göre değiştirilir.
- *Emülatörde "sunucuya ulaşılamadı":* backend çalışıyor olmalı (`http://localhost:5000/swagger` açılmalı);
  emülatör bilgisayara `10.0.2.2` adresiyle ulaşır, ayrıca ayar gerekmez.
- *Backend olmadan denemek için* `flutter run --dart-define=USE_MOCK=true` yeterlidir.

## Testler

```powershell
cd backend;    dotnet test          # birim testleri (gerçek API yanıtlarıyla)
cd mobile_app; flutter test         # model, ekran ve okunuş verisi testleri (örnek veriyle)
```

Okunuş rehberindeki her sesin örnek kelimelerinin o sesi gerçekten içerdiği, kelimelerin
Wiktionary okunuşlarıyla denetlenir ([`mobile_app/test/fixtures/example_ipa.json`](mobile_app/test/fixtures/example_ipa.json)).
Örnek kelimeler değişirse okunuşlar yeniden indirilir: `cd mobile_app; dart run tool/fetch_example_ipa.dart`.

Backend testleri, gerçek servis yanıtlarından alınmış örnekleri
([`backend/DictionaryApi.Tests/Samples/`](backend/DictionaryApi.Tests/Samples/)) kullanır; internet bağlantısı gerektirmez.

## Klasör yapısı

```text
backend/
  DictionaryApi.Domain/          varlıklar ve iş kuralları (önbellek süresi, kelime normalizasyonu)
  DictionaryApi.Application/     servisler, DTO'lar, arayüzler
  DictionaryApi.Infrastructure/  EF Core, Free Dictionary / Wiktionary / Commons ses / MyMemory istemcileri
  DictionaryApi.Api/             REST controller'lar, Swagger
  DictionaryApi.Tests/           xUnit testleri (Samples/: gerçek API yanıt örnekleri)
mobile_app/
  lib/core/      tema, yapılandırma     lib/screens/   ekranlar
  lib/models/    veri modelleri         lib/state/     Provider sınıfları
  lib/data/      IPA sesleri, ipuçları  assets/ipa/audio/  ses kayıtları
  lib/services/  API, ses, tercihler    lib/widgets/   ortak bileşenler
  tool/          veri indirme, simge üretimi (make_icons.ps1)   test/  birim ve arayüz testleri
```

## Veri kaynakları ve lisanslar

- [Free Dictionary API](https://dictionaryapi.dev/): tanım, okunuş (IPA), örnek ve eş anlamlılar
  (veriler Wiktionary kaynaklı, [CC BY-SA](https://creativecommons.org/licenses/by-sa/3.0/))
- [Wiktionary](https://en.wiktionary.org/): Türkçe–İngilizce çeviriler
  ([CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/))
- [MyMemory Translation API](https://mymemory.translated.net/): çapraz kontrol ve yedek çeviri
- [Wikimedia Commons](https://commons.wikimedia.org/): kelimelerin telaffuz kayıtları (çoğu CC BY-SA) ve okunuş rehberindeki
  ses kayıtları (CC BY-SA 3.0, CC0, kamu malı; yazarlar [`credits.json`](mobile_app/assets/ipa/audio/credits.json) içinde)
- [Libre Baskerville](https://github.com/impallari/Libre-Baskerville) yazı tipi:
  [SIL Open Font License 1.1](mobile_app/assets/fonts/OFL.txt)

Uygulamada tüm kaynaklar ve kayıtların yazarları Ayarlar › Kaynaklar ve lisanslar sayfasında listelenir.

Kaynak kod [MIT lisansı](LICENSE) ile yayınlanır.
