# Geliştirme Ortamı Kurulumu

Projenin geliştirildiği bilgisayardaki kurulumun özeti. Bu bilgisayarda C: diskinde yer az olduğu için
Flutter, Android ve önbellek klasörleri **D:** diskine kuruldu; başka bir bilgisayarda varsayılan
konumlar kullanılabilir. Gereken sürümler README'deki "Hızlı başlangıç" tablosundadır.

## Kurulu araçlar

| Araç | Sürüm | Konum |
|---|---|---|
| Flutter SDK | 3.50.2 (Dart 3.14.2) | `D:\dev\flutter` |
| Java JDK (Microsoft OpenJDK) | 17 | `D:\dev\jdk-17` |
| Android SDK (komut satırı araçları) | Platform 36, Build-tools 36.0.0 | `D:\Android\Sdk` |
| Android emülatörü | 37.3 | `D:\Android\Sdk\emulator` |
| Sanal cihaz (AVD) | Pixel 7, Android 36, 2 GB RAM | `D:\Android\avd\Pixel_7_API_36.avd` |
| .NET SDK | 10.0.401 | `C:\Program Files\dotnet` |
| Visual Studio Community | 2026 (18.10) | `C:\Program Files\Microsoft Visual Studio\18` |
| SQL Server LocalDB | 2025 (17.0) | `(localdb)\MSSQLLocalDB` |
| VS Code eklentileri | Flutter, Dart | — |

Android Studio kurulmadı: bilgisayarın RAM'i (8 GB) sınırlı olduğu için
yalnızca SDK ve emülatör kullanılıyor; Flutter geliştirmesi VS Code'da yapılıyor.

## Kullanıcı ortam değişkenleri

| Değişken | Değer | Neden |
|---|---|---|
| `JAVA_HOME` | `D:\dev\jdk-17` | Android derlemesi (Gradle) için |
| `ANDROID_HOME`, `ANDROID_SDK_ROOT` | `D:\Android\Sdk` | Android SDK konumu |
| `ANDROID_AVD_HOME` | `D:\Android\avd` | Emülatör diskleri C:'yi doldurmasın |
| `ANDROID_USER_HOME` | `D:\Android\.android` | Android ayar/önbellek klasörü |
| `GRADLE_USER_HOME` | `D:\dev\.gradle` | Gradle önbelleği (birkaç GB) |
| `PUB_CACHE` | `D:\dev\.pub-cache` | Flutter paket önbelleği |

PATH'e eklenenler: `D:\dev\flutter\bin`, `D:\dev\.pub-cache\bin`, `D:\dev\jdk-17\bin`,
`D:\Android\Sdk\platform-tools`, `D:\Android\Sdk\emulator`,
`D:\Android\Sdk\cmdline-tools\latest\bin`.

Flutter'da masaüstü (Windows/Linux/macOS) platformları kapatıldı. Web açık:
uygulama, emülatör yavaş kaldığında tarayıcıda da denenebilir (aşağıya bakın).

## Emülatör donanım hızlandırması (yapıldı — WHPX etkin)

Emülatörün çalışması için Windows Hypervisor Platform açılmalıdır.
**Yönetici olarak** açılan PowerShell'de:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All
```

Ardından bilgisayar yeniden başlatılır. Kontrol: `emulator -accel-check`
komutu `WHPX ... is installed and usable` benzeri bir sonuç vermelidir.

## Günlük kullanım

| İş | Komut |
|---|---|
| Emülatörü başlatma | `flutter emulators --launch Pixel_7_API_36` veya VS Code'da sağ alttaki cihaz seçicisi |
| Bağlı cihazları görme | `flutter devices` |
| Kurulum kontrolü | `flutter doctor` |
| LocalDB'yi başlatma | `sqllocaldb start MSSQLLocalDB` |
| Backend'i çalıştırma (`backend/` içinde) | `dotnet run --project DictionaryApi.Api` → Swagger: `http://localhost:5000/swagger` (veritabanı ilk açılışta otomatik oluşturulur) |
| Backend testleri | `dotnet test DictionaryApi.slnx` |
| Uygulamayı çalıştırma (`mobile_app/` içinde) | `flutter run` (geliştirme, hot reload) |
| Backend olmadan çalıştırma | `flutter run --dart-define=USE_MOCK=true` (örnek veriler `assets/mock/`) |
| Farklı backend adresi | `flutter run --dart-define=API_BASE_URL=http://<ip>:5000` |
| Sunum için hızlı sürüm | `flutter build apk --release` → `adb install -r build/app/outputs/flutter-apk/app-release.apk` |
| Flutter testleri | `flutter test` |
| Tarayıcıda test (emülatörsüz) | `flutter run -d web-server --release --web-port 8080` → `http://localhost:8080` (Edge veya Chrome) |
| Yeni migration | `dotnet ef migrations add <Ad> --project DictionaryApi.Infrastructure --startup-project DictionaryApi.Api --output-dir Persistence/Migrations` |

Emülatör ve Visual Studio birlikte çok RAM kullanır; geliştirme sırasında
gereksiz uygulamaları (tarayıcı sekmeleri vb.) kapatmak performansı artırır.

## Tarayıcıda test

Emülatör bu bilgisayarda yavaş çalıştığı için uygulama tarayıcıda da açılabilir.
Kod aynıdır; yalnızca test kolaylığı içindir, asıl hedef platform Android'dir.

1. Backend çalışıyor olmalı (`http://localhost:5000`).
2. `mobile_app/` içinde: `flutter run -d web-server --release --web-port 8080`
   (ilk derleme 1–2 dakika sürer).
3. Tarayıcıda `http://localhost:8080` açılır; uygulama telefon genişliğinde ortalanır.
   Telefon görünümü için F12 → cihaz araç çubuğu (Ctrl+Shift+M) da kullanılabilir.
4. Kod değişince terminalde `q` ile durdurup komutu yeniden çalıştır, ardından tarayıcıyı yenile
   (release modunda hot reload yoktur).

Notlar:
- Backend, tarayıcıdan gelen istekleri yalnızca geliştirme ortamında ve yalnızca
  `localhost` adreslerinden kabul eder (CORS).
- Tarayıcı ayrı bir depolama kullanır: ad ve tema ayarı emülatörden bağımsızdır.
  Defter ve geçmiş ise backend'de olduğu için ikisinde de aynı görünür.

## Gerçek telefonda çalıştırma (Android)

Telefonda **Geliştirici seçenekleri → USB hata ayıklama** açık olmalıdır.

**USB kablosuyla (önerilen):** Telefon, bilgisayardaki backend'e kablo üzerinden ulaşır;
IP adresi veya güvenlik duvarı ayarı gerekmez.

1. Backend'i her zamanki gibi çalıştır (`dotnet run --project DictionaryApi.Api`).
2. Telefonu bağla ve `adb devices` ile göründüğünü kontrol et.
3. `adb reverse tcp:5000 tcp:5000` (telefondaki `localhost:5000` → bilgisayardaki backend;
   telefon her yeniden bağlandığında tekrarlanır).
4. `mobile_app/` içinde: `flutter run --dart-define=API_BASE_URL=http://localhost:5000`

**Wi-Fi ile:** Telefon ve bilgisayar aynı ağda olmalıdır.

1. Bilgisayarın IP adresini öğren: `ipconfig` → "IPv4 Address" (ör. `192.168.1.20`).
2. Backend'i ağa açık profille başlat: `dotnet run --project DictionaryApi.Api --launch-profile wifi`
3. Windows güvenlik duvarı ilk seferde izin isterse "Özel ağlar" için izin ver.
   İstemezse yönetici PowerShell'de bir kez:
   `New-NetFirewallRule -DisplayName "EN-TR Sozluk API" -Direction Inbound -Protocol TCP -LocalPort 5000 -Profile Private -Action Allow`
4. `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5000`

Not: Düz HTTP bağlantısına herhangi bir adresle yalnızca **debug** derlemesinde izin verilir
(`android/app/src/debug/res/xml/network_security_config.xml`). Release derlemesi yalnızca
emülatör (`10.0.2.2`) ve `localhost` adreslerine düz HTTP ile bağlanır; bu yüzden USB yöntemi
release APK ile de çalışır.
