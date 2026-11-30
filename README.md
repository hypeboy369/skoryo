# Skoryo

Skoryo, Türkçe ve İngilizce oynanabilen tek oyunculu bir futbol menajerliği prototipidir. Türkiye 1. Lig veya Türkiye 2. Lig'deki 36 kurgusal kulüpten birini seçip teknik direktör olarak sezona başlayabilirsin.

## Bilgisayarda oyna

Proje Flutter 3.44.4 ve beraberinde gelen Dart 3.12.2 ile test edildi. Web sürümü için Chrome gerekir. Kaynak kodunu indirdikten sonra depo kökünden çalıştır:

```sh
flutter pub get --enforce-lockfile
cd app
flutter run -d chrome
```

Ana menüden **Hızlı maç** ile doğrudan sahaya çık. **Kariyer** ile teknik direktör adını, portreni, ligini ve kulübünü seç. Gelen kutusunda sponsora yanıt verebilir ve maç raporlarını okuyabilirsin. Kadro ekranında bir oyuncuya dokunarak güncel sezonun gol ve asist sayılarını görebilirsin. Kariyer otomatik kaydedilir. Web kayıtları kullandığın tarayıcıya ve sitenin adresine bağlıdır.

## Test ve web dağıtımı

Depo kökünde `dart run tool/check.dart --full` biçimlendirmeyi, statik analizi, oyun kurallarını, maç simülasyonunu ve Flutter arayüz testlerini çalıştırır. Daha kısa yerel kontrol için `--full` seçeneğini kaldırabilirsin.

```sh
cd app
flutter build web --release --no-pub
```

Web çıktısı `app/build/web/` klasöründedir. GitHub Actions her push ve pull request için tam kontrolü ve web derlemesini çalıştırır. Başarılı çalışmanın **Artifacts** bölümünde `skoryo-web` paketi bulunur. Bir alt dizinde barındıracaksan web derlemesine örneğin `--base-href /skoryo/` ekle.

## Proje yapısı

| Dizin | İçerik |
| --- | --- |
| `app/` | Flutter ekranları, dil dosyaları, kulüp verileri ve oyun görselleri |
| `packages/game_core/` | Kariyer, kadro, sezon geçişi ve kayıt biçimi |
| `packages/match_engine/` | Maç simülasyonu ve tekrar oynatma |
| `tools/` | Veri doğrulama, simülasyon araçları ve paketler arası testler |

Tamamlanan çalışmalar ve açık özellikler [geliştirme günlüğünde](INSTRUCTIONS.md), kilometre taşları [proje planında](PROMPTS.md) yer alır. Mobil mağaza dağıtımı ve imzalı mobil paketler geliştirme planındadır.

## Lisans

Copyright (C) 2026 Metehan

Bu program özgür yazılımdır; GNU Genel Kamu Lisansı sürüm 3 (GPL-3.0) koşulları altında yeniden dağıtabilir ve değiştirebilirsin. Tam metin için [LICENSE](LICENSE) dosyasına bak.
