# Skoryo — INSTRUCTIONS

> **Son güncelleme:** 2026-11-30 · **Aktif adım:** P11 gelen kutusunda maç raporları ve süreli sponsor kararı hazır. · **Sıradaki geliştirme:** Diğer P11 karar kartları ve P05A.
>
> Bu dosya projenin tek doğruluk kaynağıdır: kullanılan dil ve teknolojiler, mimari, kurallar, oyun tasarımı, durum ve geliştirme günlüğü burada tutulur. Promptlar `PROMPTS.md` dosyasındadır.
>
> **Yapay zekâ ajanı:** her oturumda §0 protokolünü uygula. Her geliştirmeden sonra bu dosyayı güncellemek zorunludur (§0.3).
>
> **Plan revizyonu (2026-11-23):** adımlar kilometre taşlarına bölündü (§9), gereksinimler eklendi (§13). P09'dan önce P05A ve P08A yapılır.
>
> **Kod denetimi (2026-11-26):** depoda P06–P14 için prototip kod var ama bu dosyaya işlenmemişti. §9'daki notlar gerçek durumu gösterir; bulgular §11'dedir. Kutular kalite kapısı yeşil olmadan işaretlenmez.

---

## 0. Ajan protokolü

### 0.1 Oturum başında
1. Bu dosyayı oku. §0–§7 ve §9–§11 her oturumda okunur; §8 ile §12'nin eski girdileri yalnızca gerektiğinde. §13'ten çalıştığın kilometre taşının satırlarını oku.
2. Prompt'un önkoşulu §9'da tamamlanmış mı bak. Değilse dur ve bildir.
3. Dokunacağın alandaki mevcut kodu oku, kurulu desene uy (§4.1).
4. Koda başlamadan 5–10 maddelik plan yaz. Prompt "onay bekle" demiyorsa onay bekleme.

### 0.2 Çalışırken
- Yalnızca prompt'un kapsamında çalış. Kapsam dışında sorun görürsen düzeltme, §11'e yaz.
- Yeni paket ancak gerekçesiyle eklenir ve §2 tablosuna işlenir.
- Prompt bu dosyadaki bir kuralla çelişirse dur, çelişkiyi yaz, kullanıcıya sor.
- Denge sayısı veya tasarım kuralı değiştirirsen kodu ve §6'yı birlikte güncelle.
- Çalışmayan işi "tamam" işaretleme. Yarım bıraktığın her şeyi §11'e yaz.

### 0.3 Oturum sonunda: bu dosyayı güncelle
Her geliştirmeden sonra, istisnasız:
1. Kalite kapısını çalıştır (§5), sonucu not al.
2. **§9**: biten adımı işaretle, en üstteki "Aktif adım / Sıradaki" satırını güncelle.
3. **§12**: en üste yeni günlük girdisi ekle (şablon orada). Tarihi sistemden al (`date +%F`), tahmin etme.
4. **§10**: yeni karar veya plandan sapma varsa satır ekle.
5. **§2**: paket veya sürüm değiştiyse tabloyu güncelle.
6. **§11**: yeni sorun, borç veya BLOCKED ekle; çözüleni sil.
7. **§3, §4, §6**: mimari, kural veya tasarım değiştiyse metnin kendisini düzelt. Eski bilgi kalmasın.
8. En üstteki "Son güncelleme" tarihini yenile.
9. Değişiklikleri tek commit yap (§4.6). Push etme.
10. Kullanıcıya kısa özet ver: yapılan, test sonucu, açık kalanlar.

Günlük 30 girdiyi geçince en eski girdileri `docs/devlog-arsiv.md` dosyasına taşı (silme).

### 0.4 BLOCKED protokolü
Eksik bilgi, kullanıcı kararı, hesap/anahtar/imza ihtiyacı veya bozuk araç zinciri varsa dur. Yanıtına ve §11'e şunu yaz:

`BLOCKED: <neden> | Denenen: <...> | Kullanıcıdan istenen: <...>`

Etrafından dolanma; uydurma veri, sahte anahtar veya sessiz mock kullanma.

---

## 1. Proje özeti

| | |
|---|---|
| Çalışma adı | Skoryo (kesin değil; uygulama adı ve paket kimliği P21'de kesinleşir) |
| Tür | Futbol menajerlik + 2D kuşbakışı maç simülasyonu |
| Platform sırası | 1) iOS + Android → 2) tarayıcı → 3) Windows. Tek kod tabanı |
| Mod sırası | 1) Offline tek oyunculu kariyer → 2) Online ligler |
| Sürüm planı | M1 tek maç → M2 MVP (tek lig, kapalı test) → M3 sürüm 1.0 → M4 sürüm 1.1 → online → tarayıcı → Windows (§9) |
| Diller | Türkçe (varsayılan), İngilizce |
| Oturum hedefi | 3–8 dakika, dikey ekran, tek el |

**Konumlandırma:** OSM kadar çabuk oynanır, FM gibi "kararım sonucu değiştirdi" hissi verir, maçı HaxBall sadeliğinde (daireler ve top) gösterir. Taktik, idman, sözleşme, basın gibi sistemlerin hepsi vardır ama hiçbiri oyuncuyu ayrıntıya boğmaz (§6.1).

---

## 2. Teknoloji yığını

**Diller:** Dart (istemci, maç motoru, oyun çekirdeği, araçlar). Faz 5'te sunucu için C# eklenir.

| Katman | Teknoloji | Alt sınır | Sabitlenen sürüm | Not |
|---|---|---|---|---|
| SDK | Flutter (stable) + Dart | 3.44.4 / 3.12.2 | 3.44.4 / 3.12.2 | K12 |
| UI kiti | Flutter Material | SDK | Flutter 3.44.4 | Şablonun ürettiği `package:flutter/material.dart` |
| 2D çizim | `flame` | 1.38 | Kurulum bekliyor | Yalnızca maç görünümü |
| Durum yönetimi | `flutter_riverpod` | 2.6.1 | 2.6.1 | Notifier / AsyncNotifier. Kod üretimi yok |
| Yönlendirme | Flutter Router | SDK | Flutter 3.44.4 | go_router geçişi §11 |
| Yerelleştirme | `flutter_localizations` + `intl` (gen-l10n, ARB) | SDK | Flutter 3.44.4 / intl 0.20.2 | |
| Model eşitliği | `collection` | 1.19.1 | 1.19.1 | Yapısal eşitlik ve hash. Planlanan equatable geçişi §11 |
| Sıkıştırma | `archive` | 4.0.9 | 4.0.9 | Kayıt için gzip, web uyumlu |
| Dosya yolu | `path_provider` | güncel | P11 doldurur | Mobil ve masaüstü kayıt |
| Günlükleme | `logging` | 1.3.0 | 1.3.0 | `print` yasak |
| Test | `test`, `flutter_test` | SDK ile uyumlu | 1.31.0 / Flutter 3.44.4 | |
| Lint | `lints`, `flutter_lints` | SDK ile uyumlu | 6.1.0 / 6.0.0 | strict-casts, strict-inference, strict-raw-types |

**Planlanan yükseltme (K25):** P05A'da Flutter güncel kararlı sürüme (hedef en az 3.50) ve paketler güncel sürümlere çıkarılır, `flame` ve `go_router` eklenir, Riverpod güncel ana sürüme taşınır. Model eşitliğinde `collection` kalır. Tablo o adımda güncellenir.

**Sonraki fazlarda eklenecekler (şimdi ekleme):** ses (P19), `google_mobile_ads` + `in_app_purchase` (P22), sunucu: .NET LTS + ASP.NET Core + PostgreSQL + Dapper + Hangfire + SignalR (P23'te kullanıcıyla teyit edilir).

**Platform notları**
- iOS: Swift Package Manager kullan, CocoaPods'a yeni bağımlılık kurma.
- Web: `flutter build web --wasm`.
- Windows derlemesi Windows makinesi veya CI ister.
- İsteğe bağlı ajan araçları: resmî Dart/Flutter MCP sunucusu (`dart mcp-server`) ve Flutter agent skills. Kurulum: https://docs.flutter.dev/ai/get-started

**Bağımlılık kuralı:** Yeni paket = gerekçe + bu tabloya satır + §10'a karar. `build_runner` gerektiren paket eklenmez (K06).

---

## 3. Mimari

### 3.1 Depo yapısı
```
SkoryoMobileGame/
├── INSTRUCTIONS.md, PROMPTS.md
├── AGENTS.md, CLAUDE.md      # yalnızca bu dosyaya yönlendirir (P00 oluşturur)
├── pubspec.yaml              # pub workspace kökü
├── tool/check.dart           # kalite kapısı
├── packages/
│   ├── match_engine/         # saf Dart: fizik, oyuncu YZ, kurallar, olaylar, replay
│   └── game_core/            # saf Dart: modeller, kariyer dünyası, kayıt, veri paketi
├── app/                      # Flutter: ekranlar, durum, Flame maç görünümü, depolama
│   ├── lib/{app,features,match_view,shared,infrastructure,l10n}
│   └── assets/{data,content,icons,avatars,images} # veri paketi, metinler, kesilmiş görseller
├── tools/                    # Dart CLI: sim_match, sim_bench, season_sim, data_gen, slice_sheet, engine_cli
├── docs/                     # kalibrasyon, denge raporu, devlog arşivi, online mimari, design/ (görsel kaynaklar)
└── server/                   # Faz 5 (şimdilik yok)
```

### 3.2 Bağımlılık yönü
`app → game_core → match_engine` ve `tools → game_core, match_engine`. Ters yön yasak.

- **match_engine:** yalnızca maç. Kendi girdi tipleri vardır (`MatchSetup`, `TeamSheet`, `EnginePlayer`); `game_core` modellerini bilmez. Böylece sunucuda tek başına çalışır.
- **game_core:** kariyer dünyası: modeller, takvim, lig, transfer, finans, gelişim, moral, basın, kayıt, veri paketi, hızlı simülasyon. Flutter bilmez.
- **app:** ekranlar, durum yönetimi, maç görünümü, depolama ve platform uyarlamaları. Oyun kuralı içermez, kuralı `game_core`'dan çağırır.

`packages/` altında Flutter importu ve `dart:io` yasaktır.

### 3.3 Veri akışı
Kullanıcı eylemi → Riverpod Notifier → `game_core` komutu → yeni `World` durumu → arayüz yeniden çizilir → otomatik kayıt.

### 3.4 Determinizm
- Rastgelelik yalnızca tohumlu `Rng` ile üretilir. Alt akışlar `rng.fork('etiket')` ile ayrılır.
- Motor ve çekirdekte `DateTime.now()` ve tohumsuz `Random()` yasak.
- RNG 32-bit aritmetik kullanır (web'de de aynı diziyi üretmesi için).
- Aynı tohum + aynı girdi → aynı platformda aynı sonuç. Platformlar arası bit eşitliği hedef değil: online modda otorite sunucudur, istemci sunucunun replay'ini oynatır.
- Aynı tohumla sonucu değiştiren her motor değişikliği `engineVersion` sabitini artırır.

### 3.5 Zaman
- **Kariyer:** gün tabanlı `GameDate`. Gerçek zaman sayacı yok; ilerleme "Devam" düğmesiyle.
- **Maç:** sabit adım 60 tick/sn, YZ kararı 10 Hz, devre başına 135 sn oyun süresi (yalnızca top oyundayken sayar). Skorbord bunu 0–90 dakikaya eşler. İzleme hızları: 1x, 2x, 4x, "sonuca git".

### 3.6 Kayıt
Tek `World` anlık görüntüsü → JSON → gzip. `saveVersion` + sıralı migration fonksiyonları. 3 kayıt yuvası + otomatik kayıt. Depolama `SaveStore` arayüzünün arkasındadır (mobil/masaüstü: dosya, web: IndexedDB).

### 3.7 Maç kaynakları
- `MatchSimulator` arayüzü: `FullEngineSimulator` (kullanıcının maçı, tam fizik) ve `QuickSimulator` (diğer maçlar, istatistiksel).
- Görsel taraf `MatchFrameSource` arayüzünden beslenir: canlı motor veya replay. Maç ekranı ikisini ayırt etmez.

---

## 4. Kod kuralları

### 4.1 Desen önceliği
Bir iş için kurulu desen varsa onu kullan. Yeni desen veya kitaplık getirmek karar kaydı (§10) ister. Bir özelliği değiştirirken başka özelliğin dosyalarına dokunma.

### 4.2 Dil
- Kod, tanımlayıcılar, kod yorumları ve commit mesajları İngilizce.
- Kullanıcıya görünen her metin ARB veya içerik dosyasından gelir (TR + EN). Kod içine gömülü metin yok.
- Bu dosya ve `docs/` Türkçe.

### 4.3 Dart
- `dart format` ve lint temiz. `dynamic` yok.
- Modeller immutable: `final` alanlar, `copyWith`, `toJson/fromJson`, yapısal eşitlik (§2, K13). Her model için gidiş-dönüş (round-trip) testi zorunlu.
- Olaylar ve komutlar `sealed class`.
- Sihirli sayı yok: maç sabitleri `EngineConfig`, kariyer/denge sabitleri `BalanceConfig` içinde.
- Hata yutma yok. Beklenen hatalar tipli sonuçla döner, beklenmeyenler loglanır.
- Maç tick döngüsünde gereksiz nesne üretme (performans bütçesi §6.9).

### 4.4 Flutter ve arayüz
- Özellik bazlı klasör: `features/<ad>/{presentation,application}`. Widget'lar kural içermez.
- Dikey telefon önce (en küçük 360×640). Kırılım noktaları ilk günden: ≥600 tablet, ≥1024 masaüstü. Web ve Windows bu sayede ucuza gelir.
- Dokunma hedefi en az 48 dp, yazı ölçeği 1.3'e kadar taşma yok, listeler tembel yüklenir.
- Renk ve boşluk tema belirteçlerinden gelir, sabit kodlanmaz.
- Görsel dil §6.11'dedir. Ekranlar ortak sticker bileşenleriyle kurulur; ekran başına yeni stil icat edilmez.
- Ekran geçişi 300 ms'yi, maç görünümünde kare süresi 16 ms'yi aşmaz.

### 4.5 Test
- Oyun mantığı (motor, çekirdek) testsiz eklenmez.
- Rastgele içeren testler sabit tohum kullanır.
- İstatistiksel testler geniş toleranslıdır ve `slow` etiketi taşır.

### 4.6 Git
- Conventional Commits, İngilizce. Prompt başına tek commit. Push yok.
- Anahtar, parola, imza dosyası depoya girmez.

### 4.7 Yasaklar
- Gerçek logo, forma tasarımı, oyuncu fotoğrafı, lig/federasyon/sponsor markası.
- Ajanın kendi başına gerçek kişi verisi (isim, doğum tarihi, nitelik) üretmesi (§7).
- Faz 1–4'te ağ çağrısı (oyun tamamen offline çalışır).
- Onaysız analitik veya izleme.
- `print`, §11'de karşılığı olmayan `TODO`.
- Bekleme zamanlayıcısı ve satın alınabilir güç (K07).

---

## 5. Kalite kapısı

| Komut | Ne yapar | Ne zaman |
|---|---|---|
| `dart run tool/check.dart` | biçim + analiz + tüm hızlı testler | her oturum sonunda |
| `dart run tool/check.dart --full` | yukarıdakiler + kalibrasyon ve sezon simülasyonu regresyonu | motor veya denge değiştiğinde (P08'den sonra) |

**"Bitti" tanımı:** (1) prompt'un kabul kriterleri sağlandı, (2) kalite kapısı yeşil, (3) yeni oyun mantığının testi var, (4) görünen metinler TR + EN, (5) 360×640 ve 1280×800'de taşma yok, (6) bu dosya güncel.

---

## 6. Oyun tasarımı

### 6.1 Tasarım ilkeleri
1. **Az karar, büyük etki.** Her sistemde 3–5 seçenek bulunur. Her seçeneğin artısı ve eksisi arayüzde tek satırla yazar.
2. **Sıkmayan derinlik.** Her rutin iş "Yardımcıya bırak" ile otomatikleşir (kadro, idman, sözleşme yenileme, basın). Yardımcı açıkken iki maç arası zorunlu işlem 3 dokunuşu geçmez.
3. **Sonuç görünür.** Her maç ve hafta sonunda "Kararlarının etkisi" özeti çıkar (ör. "Yüksek pres 9 top kazandırdı, 70. dakikadan sonra kondisyon düştü").
4. **Baskın strateji yok.** Taktikler birbirini taş-kâğıt-makas gibi keser ve kadroya uygunluk önemlidir. Tek bir ayar her rakibi yenmez (§6.10).
5. **Bekletme yok.** Gerçek zamanlı sayaç yok, güç satın alınmaz.
6. **Dürüst şans.** Zar vardır ama sınırlıdır; aynı kararlar uzun vadede aynı yöne götürür.
7. **Her karar birikir.** Tek bir röportaj maç kazandırmaz, ama bir sezon boyunca iyi yönetilen moral ve güven fark yaratır.

### 6.2 Çekirdek döngü
Ana Sayfa → karar kartları (basın, teklif, sakatlık, yönetim) → kadro ve taktik → haftalık idman → maç günü (isteğe bağlı maç öncesi röportaj → canlı 2D maç, müdahale, en çok 2 kritik an kartı, devre arası konuşması → maç sonu raporu) → "Devam".

Varsayılan Yelora veri paketinde iki kademede 18’er kulüp ve 36 üyeli bir kupa bulunur. Kademeler arasında üç kulüp yer değiştirir. Kadrolar 24 oyuncuyla başlar, itibarı en az 60 olan kulübe altıncı hücumcu eklenir. İlk kadro 4-4-2 olarak kurulur.

Sezon 1 Temmuz günü başlar. İlk yedi gün sezonun birinci haftasıdır. Sezon: çift devreli lig + kupa. Sezon sonu: hedef değerlendirmesi, terfi/düşme, sözleşmeler, altyapı, yeni hedef.

Kilometre taşı M2'de (MVP) kariyer yalnızca 1. kademede oynanır; transfer, finans, terfi/düşme ve kupa sonraki kilometre taşlarında açılır (§9, §13.4).

### 6.3 Oyuncu modeli
- **Pozisyonlar:** GK, DL, DC, DR, DM, ML, MC, MR, AML, AMC, AMR, ST. Her oyuncunun 1 ana, 0–2 yan pozisyonu olur.
- **Pozisyon dışı cezası (efektif nitelik):** yan pozisyon −%5, aynı hatta yabancı pozisyon −%12, farklı hat −%25.
- **Nitelikler (1–99), 9 + 3:**
  - Fizik: Hız (`pace`), Dayanıklılık (`stamina`), Güç (`strength`)
  - Teknik: Pas (`passing`), Şut (`shooting`), Top Sürme (`dribbling`), Top Kapma (`tackling`)
  - Zihin: Pozisyon Alma (`positioning`), Soğukkanlılık (`composure`)
  - Kaleci: Refleks (`reflexes`), Yer Tutma (`gkPositioning`), El Becerisi (`handling`)
- **OVR:** pozisyona göre ağırlıklı ortalama. Listelerde OVR + üç grup çubuğu, ayrıntı ekranında tüm nitelikler görünür.
- **Gizli:** potansiyel, istikrar, sakatlığa yatkınlık.
- **Dinamik:** kondisyon (0–100), moral (0–100), form (son 5 maç puanı), sakatlık, ceza.
- **Kişilik (tek etiket):** Lider, Hırslı, Sakin, Hassas, Profesyonel. Basın ve konuşmalara tepkiyi belirler.
- **Yaş eğrisi:** 16–23 hızlı gelişim, 24–29 zirve, 30+ fiziksel düşüş.

### 6.4 Taktik
- **Diziliş (8):** 4-4-2, 4-3-3, 4-2-3-1, 4-1-4-1, 4-5-1, 3-5-2, 3-4-3, 5-3-2.
- **Takım ayarları (6):**

| Ayar | Seçenekler | Takas |
|---|---|---|
| Anlayış | Çok savunmacı / Savunmacı / Dengeli / Hücumcu / Çok hücumcu | Önde adam sayısı ↔ arkada boşluk |
| Pres | Düşük / Orta / Yüksek | Top kazanma ↔ kondisyon ve arkaya atılan top |
| Tempo | Yavaş / Normal / Hızlı | Pozisyon sayısı ↔ pas hatası |
| Genişlik | Dar / Normal / Geniş | Kanat alanı ↔ merkez sıkılığı |
| Pas tarzı | Kısa / Karma / Uzun | İsabet ↔ hızlı ilerleme |
| Savunma hattı | Geride / Normal / Önde | Sıkışık alan ↔ arkaya koşu riski |

- **Sorumlular:** kaptan, penaltıcı, serbest vuruşçu, kornerci.
- **Maç içi:** 5 oyuncu değişikliği, ayar değişimi, 4 hızlı talimat (Baskıyı artır, Topu tut, Kanatları kullan, Geri çekil).
- **Kritik an kartı:** maç başına en çok 2 kez maç durur ve durumu tek cümleyle söyleyen 3 seçenekli kart çıkar (ör. "70. dakika, 1-1"). Seçenekler mevcut komutlara karşılık gelir (ayar değişimi, hızlı talimat, değişiklik önerisi); ayrıca "Dokunma" seçeneği vardır. Yardımcı açıkken veya "Sonuca git" seçildiğinde kart çıkmaz.
- **Ön ayar:** 3 kayıtlı taktik.
- **Taktik uyumu (0–100):** aynı diziliş ve ayarlarla oynadıkça artar, değişince düşer. Sık taktik değiştirmenin bedeli budur.
- **Rakip raporu:** rakibin beklenen dizilişi, tarzı ve tek satırlık öneri. Ücretsizdir.

### 6.5 İdman
Haftada tek seçim: **odak** (Hücum / Savunma / Kondisyon / Taktik / Dinlenme) + **yoğunluk** (Hafif / Normal / Yoğun).

- Odak ilgili niteliklerin gelişimini hızlandırır. Taktik odağı taktik uyumunu artırır. Dinlenme kondisyon ve morali toplar, gelişim vermez.
- Yoğunluk arttıkça gelişim de sakatlık riski ve yorgunluk da artar.
- En çok 3 oyuncuya bireysel program verilir (nitelik grubu seçilir).
- "Yardımcıya bırak" fikstüre göre seçim yapar.

### 6.6 Transfer ve sözleşme
- **Teklif:** tek sayı (bonservis). Kulüp kabul eder, karşı teklif verir veya reddeder. En çok 3 tur.
- **Sözleşme, 3 kaldıraç:** maaş, süre (1–5 yıl), rol vaadi (As / Rotasyon / Yedek / Gelecek vadeden). Kabul olasılığı çubuğu canlı görünür. Oyuncunun sabrı 3 turdur.
- **Rol vaadi tutulmazsa** oyuncunun morali düşer ve ayrılmak ister.
- **Yenileme:** son 12 ayda karar kartı gelir. Yardımcı belirlenen maaş tavanı içinde halledebilir.
- **Dönemler:** yaz ve kış. Kadro 18–30 oyuncu.
- **Gözlemci:** tanınmayan liglerdeki oyuncuların nitelikleri aralık olarak görünür, rapor netleştirir (bilgi seviyesi 0–3). Sürüm 1.1'de gelir (P18A); o zamana kadar tüm nitelikler görünür.

### 6.7 Moral, basın ve konuşmalar
- **Moral kaynakları:** sonuçlar, forma süresi ile rol vaadi uyumu, sözleşme durumu, basın cevapları, takım konuşmaları, kaptanın etkisi.
- **Röportaj kartı:** 1 soru + 3 cevap. Cevaplar ton taşır (Sakin / İddialı / Sert). Her cevabın olası etkisi ikonla ipucu olarak görünür (takım morali, oyuncu morali, taraftar, yönetim, baskı); kesin sayı gizlidir.
- **Tetikleyiciler:** önemli maç öncesi, maç sonu, 3+ maçlık seri, transfer söylentisi, mutsuz oyuncu, yönetim baskısı.
- **Sıklık:** haftada en çok 2 kart. Her kart "Yardımcı konuşsun" ile atlanabilir (nötr etki).
- **Koşullu sonuç:** iddialı söz ardından başarı gelirse ödül, gelmezse ceza getirir.
- **Kişilik çarpanı:** örnek: Hassas oyuncu eleştiriden iki kat etkilenir, Hırslı oyuncu iddialı sözle motive olur.
- **Menajer imajı** (Mütevazı / Özgüvenli / Sert): cevaplarla birikir. İmajla tutarlı cevabın etkisi artar, sık zikzak etkiyi azaltır.
- **Takım konuşması:** devre arasında (ve büyük maç öncesinde) 3 seçenek: Sakinleştir / Motive et / Sert çık. Etki skora ve kişiliklere bağlıdır, ikinci yarıdaki morali değiştirir.
- **Sınır:** tek bir basın veya konuşma kararı ilgili maçta efektif niteliği en çok ±%3 oynatır (§6.10).

### 6.8 Ekonomi ve yönetim
- **Gelir:** maç günü (kapasite × doluluk × bilet fiyatı), sponsor, yayın ve ödül, oyuncu satışı.
- **Gider:** maaş, bonservis, tesis.
- **Anlamlı seçimler:** bilet fiyatı 3 kademe (gelir ↔ seyirci ve taraftar desteği). Sezon başı 3 sponsor teklifinden biri (sabit yüksek / başarı primli / kısa süreli).
- **Yönetim:** sezon başı lig hedefi → yönetim güveni (0–100). 20'nin altında kovulma, ardından iş teklifleri.
- **Aylık mini hedef:** yönetimden ayda en çok 1 karar kartı (ör. "Bu ay 2 genç oyuncuya ilk 11'de şans ver"). Kabul edilir veya geçilir; başarı güven ve küçük bütçe ödülü getirir.
- **Menajer itibarı (0–100):** sonuçlar ve hedef başarısıyla değişir. Sezon sonunda itibara uygun kulüplerden iş teklifi gelebilir (kovulmayı beklemeden).
- **Taraftar desteği (0–100):** seyirciyi ve ev sahibi avantajını etkiler.
- **Tesisler:** Stadyum, Antrenman, Altyapı, Sağlık. Seviye 1–5. İnşa süresi oyun günü cinsindendir. Sürüm 1.1'de gelir (P18A); o zamana kadar seviyeler kulüp itibarından türetilen sabit değerlerdir.

### 6.9 Maç motoru ilkeleri

Mevcut motor sürümü 2. Fizik tabanı sürüm 1, betikli maç kuralları sürüm 2’dir. Ofsayt varsayılan olarak kapalıdır. Maç saati yalnızca canlı oyunda ilerler.
- **Saha:** 105 × 68 birim, merkez (0,0), x ekseni kaleler arası. Ev sahibi ilk yarı +x'e hücum eder.
- **Diskler:** oyuncu yarıçapı 1.1, top 0.7 (görünürlük için gerçek ölçekten büyük, HaxBall hissi). Tüm değerler `EngineConfig`'tedir ve kalibrasyonda değişebilir.
- **Fizik:** tick başı sönüm (başlangıç: oyuncu 0.96, top 0.99), disk-disk çarpışması, direkler statik disk.
- **Top:** serbestken tam fizik. Oyuncu kontrolündeyken "yumuşak sahiplik": top oyuncunun önünde yay benzeri bağla taşınır, müdahale ve sert dönüş kontrolü kaybettirir.
- **Katmanlar:** fizik → kurallar (hakem durum makinesi) → takım beyni (şekil, pres, görev dağıtımı) → oyuncu beyni (fayda puanıyla eylem seçimi) → eylem (koşu, pas, şut, müdahale).
- **Nitelik etkisi:** nitelikler fizik parametrelerini ve hata payını belirler. Hız → azami sürat; Dayanıklılık → yorulma hızı; Güç → ikili mücadele; Pas/Şut → yön ve güç hatası; Top Sürme → kontrol kaybı olasılığı; Top Kapma → müdahale başarısı ve faul riski; Pozisyon Alma → şekle sadakat ve araya girme; Soğukkanlılık → baskı altında hata.
- **Çıktılar:** `MatchState` (her tick), `MatchEvent` akışı, `MatchResult` (skor, istatistik, 1–10 oyuncu puanı), `MatchReplay`.
- **Performans bütçesi:** tam maç, görüntüsüz: masaüstünde ≤ 150 ms, orta seviye telefonda ≤ 600 ms.

### 6.10 Etki bütçesi ve denge hedefleri
**Efektif nitelik = taban × pozisyon uyumu × kondisyon × moral × taktik uyumu (+ ev sahibi).**

| Etken | Çarpan aralığı |
|---|---|
| Kondisyon | fizik niteliklerinde 0.70–1.00, diğerlerinde 0.90–1.00 |
| Moral | 0.95–1.05 (en çok soğukkanlılık ve karar hatasında) |
| Taktik uyumu | 0.92–1.00 |
| Ev sahibi | +%2, taraftar desteğiyle +%1–3 |
| Pozisyon dışı | −%5 / −%12 / −%25 |

Önem sırası: kadro kalitesi > doğru taktik ve uyum > kondisyon > moral (basın, konuşma) > ev sahibi > şans.

**Kalibrasyon hedefleri** (`sim_bench`, eşit kadro, tarafsız saha, N ≥ 500). Başlangıç değerleridir; P08 gerçek ölçümleri yanlarına yazar, revizyon karar kaydı ister.

| Ölçüt | Hedef | Ölçülen |
|---|---|---|
| Maç başı gol | 2.4–3.0 | — |
| Beraberlik | %20–30 | — |
| Takım başı şut / isabet oranı | 8–15 / %30–45 | — |
| Pas isabeti | %70–88 | — |
| Ev sahibi galibiyeti (avantaj açık) | %42–50 | — |
| Galibiyet, OVR +5 / +10 / +20 | %48–56 / %60–72 / ≥ %85 | — |

**Karar etkisi hedefleri** (aynı kadro, tek değişken, galibiyet yüzdesi farkı):

| Karar | Hedef fark | Ölçülen |
|---|---|---|
| Doğru karşı taktik | +6–12 puan | — |
| Kondisyon %100 ve %70 | +8–15 puan | — |
| Moral 85 ve 35 | +4–9 puan | — |
| Taktik uyumu 100 ve 40 | +4–8 puan | — |
| Tek röportaj veya konuşma kararı | +1–3 puan | — |
| Baskın strateji sınırı | Hiçbir ön ayar, eşit kadroyla diğerlerine karşı ortalamada %58'i geçmez | — |

### 6.11 Görsel dil ve varlıklar
- **Tarz:** "sticker". Lacivert zemin, krem kartlar, mercan renkli birincil düğme, sarı vurgu. Kalın koyu kontur, bulanık olmayan sert gölge, eğik şerit başlıklar, iri ve kalın rakamlar.
- **Kaynak:** `docs/design/` altındaki mockup'lar ve `docs/design/DESIGN.md`. Renk kodları ve ölçüler `DESIGN.md`'den alınır; tahminle yazılmaz.
- **Ortak bileşenler:** StickerCard, StickerHeader, ChunkyButton, StatTile, Chip, SegmentedSetting, DecisionCard, PlayerRow, ClubBadge. Tüm ekranlar bunlarla kurulur.
- **İkonlar:** özel ikon seti `app/assets/icons/` (sayfalardan kesilmiş şeffaf PNG). Sette olmayan ikon için geçici olarak hazır ikon kullanılır ve eksik §11'e yazılır.
- **Avatarlar:** `app/assets/avatars/` altında chibi kafa havuzu (hedef 72 oyuncu kafası + menajerler). Her oyuncunun `avatarId` alanı vardır; dünya üretici tohumla atar, aynı kulüpte tekrar etmez. Avatar yuvarlak çerçevede, kulüp renginde halkayla gösterilir.
- **Maç:** sahada oyuncular disk olarak kalır. Avatar yalnızca kadro, oyuncu, karar kartı ve olay şeridinde kullanılır.
- **Kaynak ve ürün ayrımı:** üretim sayfaları (macenta zeminli) `docs/design/` altında durur ve uygulamaya girmez. Uygulamaya yalnızca `slice_sheet` ile kesilmiş varlıklar girer.
- **Üretim:** arayüz mockup'ları ve ikonlar ChatGPT ile, chibi karakterler Gemini ile üretilir (`docs/design/chatgpt-gorsel.md`, `docs/design/gemini-kafalar.md`). Gerçek kişiye, kulübe veya başka bir oyunun karakterine benzeyen görsel kullanılmaz.

### 6.12 Uzun vadeli motivasyon
Bekleme sayacı olmadığı için oyuncuyu geri getiren şey merak ve biriken kariyerdir:
- **Menajer itibarı ve iş teklifleri** (§6.8).
- **Aylık mini hedefler** (§6.8).
- **Sezon özeti kartı:** sezon sonunda tek ekranlık özet (sıra, en golcü, en uzun seri, sezonun öne çıkan 3 kararı). Görsel olarak paylaşılabilir; yalnızca kurgusal isimler içerir.
- **Kulüp rekorları ve geçmiş:** oynanan sezonlar, kupalar, rekorlar.
- **Senaryo modu** (sürüm 1.1): hazır başlangıç durumları ve hedefler (ör. "Son 10 maçta ligde kal").

---

## 7. Veri ve isim politikası

- Tüm isimler koddan ayrı, tek veri paketindedir: `app/assets/data/<paket>/` altında `countries.json`, `competitions.json`, `clubs.json`, `name_pools.json` ve `overrides/names.json`.
- Varsayılan paket Türkiye’nin şehir ve semtlerinden esinlenen kurgusal kulüpler ve oyuncular içerir ve üretici (`data_gen`) tarafından tohumla üretilir.
- Kullanıcı "gerçeğe yakın ama değiştirilmiş" isim listesi verirse `overrides/names.json` üzerinden uygulanır (PROMPTS: PX6). Liste kullanıcıdan gelir; ajan listede olmayan isim uydurmaz.
- Asla eklenmez: gerçek logo, forma tasarımı, oyuncu fotoğrafı veya yüzü, lig/federasyon/sponsor markası.
- Kulüp kimliği: 2 renk + baş harflerden üretilen rozet.
- İleride: oyun içi editör ve isim paketi içe/dışa aktarma.

**Risk notu:** İsimleri değiştirerek kullanmak lisanssız futbol oyunlarında bilinen bir yöntemdir, ama gerçeğe çok yakın isimler marka ve kişilik hakkı itirazı ile mağaza şikâyeti riski taşır. İsimlerin tek dosyadan değişebilmesi bu yüzden zorunludur. Mağaza görsellerinde ve açıklamasında gerçek kulüp/oyuncu çağrışımı kullanılmaz. Yayından önce bir hukukçuya danışılmalıdır.

---

## 8. Saha araştırması özeti (2026-11-22)

| Oyun | Ne yapıyor | Aldığımız | Kaçındığımız |
|---|---|---|---|
| **OSM** | Online, günde 1 resmî maç. Taktik maçtan önce kurulur, maçı yapay zekâ oynatır. Taktik: 5 oyun stili + pres, stil, tempo, topa girme sürgüleri + hat talimatları + markaj + ofsayt taktiği. İki para birimi; idman zamanlayıcılı, reklam veya premium parayla hızlanır | Az sayıda ama anlamlı taktik ayarı, rakip raporu, arkadaş ligi fikri (Faz 5) | Bekleme zamanlayıcıları, premium parayla hız, onaysız harcama, reklam yoğunluğu. Mağaza yorumlarında en sık şikâyetler bunlar; ayrıca kayıtlı taktik eksikliği ve otomatik kadronun pozisyonları yanlış dizmesi |
| **FM26** | Tek oyunculu derin kariyer. Unity'ye geçti, arayüz ve maç günü yenilendi. İncelemeler maç motorunu övdü, maçlar arası arayüzün ağırlığını eleştirdi | Kararların sonuca yansıması, maç içi müdahale, konuşma ve basının morale etkisi, top bizdeyken/rakipteyken farklı şekil | Menü kalabalığı, yavaş ekran geçişleri, onlarca nitelik ve rol |
| **HaxBall** | 2D kuşbakışı, disk fiziği. Oyuncu ve top birer disk; parametreler: yarıçap, ters kütle, sönüm, sekme katsayısı, ivme, şut gücü. Topluluk sahalarında tipik: oyuncu yarıçapı 15, sönüm 0.96, ivme 0.11–0.12, şut gücü 4.5–5.7; top sönümü 0.99 | Disk fiziği ve sade görsel dil | Fark: oyuncuları insan değil yapay zekâ yönetir, nitelikler fiziği etkiler |
| **Goley** | Kore yapımı Chagu Chagu'nun Türkiye sürümü: ücretsiz, Türkçe spikerli MMO futbol. Resmî sunucuları bugün yayında görünmüyor | Türkçe ve yerel futbol dili güçlü bir çekim noktası | Tamamen sunucuya bağlı oyun kapanınca yok olur; offline çekirdek bu yüzden önce |
| **Top Eleven** | Canlı maçta oyuncu değişikliği ve talimat, gerçek zamanlı açık artırma, premium jeton, birlikler | Canlı maçta menajer müdahalesi | Jetonla transfer avantajı |

**Stack araştırması:** Flutter 3.50 dört hedefi de (iOS, Android, web, Windows) tek kod tabanından destekliyor ve resmî ajan araçları sunuyor. Unity editöre bağımlı olduğu için ajanla çalışmayı zorlaştırıyor ve web çıktısı ağır. Godot 4'te C# ile web dışa aktarımı hâlâ deneysel. Compose Multiplatform'da web hedefi beta.

**Kaynaklar**
- https://apps.apple.com/app/id400201466
- https://gamingonphone.com/guides/online-soccer-manager-2020-tactics
- https://www.levelwinner.com/online-soccer-manager-20-21-beginners-guide-tips-tricks-strategies-for-winning-more-consistently/
- https://gamingbolt.com/football-manager-26-whats-new-whats-changed-and-what-to-expect
- https://www.pcgamer.com/games/sports/football-manager-26-review
- https://github-wiki-see.page/m/haxball/haxball-issues/wiki/Stadium-(.hbs)-File
- https://www.gaminginturkey.com/?p=3562
- https://apps.apple.com/gb/app/id459035295
- https://docs.flutter.dev/release/release-notes/release-notes-3.50.0
- https://docs.flutter.dev/ai/get-started
- https://pub.dev/packages/flame
- https://kotlinlang.org/docs/multiplatform/supported-platforms.html
- https://forum.godotengine.org/t/is-there-an-update-on-exporting-c-projects-to-web/128821
- https://fordhamiplj.org/2021/11/11/fifa-how-does-the-most-successful-sports-video-game-obtain-player-i-rights/

---

## 9. Yol haritası ve durum

Adımlar aşağıdaki sırayla yapılır (numara sırası değil, kilometre taşı sırası). Her kilometre taşının kabul ölçütü §13.4'tedir.

**M0 — Temel**
- [ ] P00 Proje iskeleti (workspace ve web derlemesi hazır, kalan kabul kontrolleri §11)
- [ ] P01 Tasarım sistemi ve uygulama kabuğu (arayüz ve 8 widget testi doğrulandı, go_router ve standart kalite kapısı açık)
- [ ] P02 Alan modeli (çekirdek ve kayıt testleri geçti, Chrome kontrolü ve standart kalite kapısı açık)
- [ ] P05A Ortam onarımı ve kabul kapanışı (tam erişimli ortam ister; P09'dan önce zorunlu, en kısa zamanda)

**M1 — Tek maç** (telefonda izlenebilir, müdahale edilebilir maç)
- [ ] P03 Veri paketi ve dünya üretici (uygulandı ve paket testleri geçti, standart kalite kapısı §11)
- [ ] P04 Fizik çekirdeği (uygulandı ve paket testleri geçti, standart kalite kapısı §11)
- [ ] P05 Kurallar ve duran toplar (uygulandı ve paket testleri geçti, standart kalite kapısı §11)
- [ ] P06 Oyuncu YZ 1: temel futbol (prototip kod var: `brain.dart`; kabul ölçütleri ve kalite kapısı doğrulanmadı, §11)
- [ ] P07 Oyuncu YZ 2: nitelikler, taktikler, çarpanlar (kısmen: taktik anahtarları ve çarpanlar motorda; sabitler `EngineConfig`'e taşınmadı, §11)
- [ ] P08 Kalibrasyon, benchmark, replay (kısmen: `sim_bench` ve replay kodlaması var; §6.10 hedefleri ölçülüp doğrulanmadı)
- [ ] P08A Görsel dil: sticker tema, ikonlar, avatarlar (P09'dan önce)
- [ ] P09 Maç ekranı (prototip: `CustomPainter`, Flame yok; sticker tema, avatar ve oyuncu adı yok)

**M2 — MVP: tek lig kariyer, kapalı test**
- [ ] P10 Takvim, lig, hızlı simülasyon (uygulandı; 2026-11-26: maç sonrası rapor, kart ve ceza, sakatlık, YZ kulüplerinin kadro seçimi eklendi; kalite kapısı bekliyor)
- [ ] P11 Yeni kariyer, ana sayfa, kayıt, gelen kutusu (menajer adı ve portresi, lig seçimi ve kulüp kartları hazır; prototip ana sayfa, 3 kayıt yuvası; gelen kutusunda sezon maç raporları, okunma durumu, basın ve sponsor seçimi var)
- [ ] P12 Kadro ve taktik ekranları (prototip: açılır listelerle çalışır; saha üstü dizilim ve sticker bileşenleri yok)
- [ ] P13 İdman, gelişim, sakatlık (uygulandı: haftalık idman, gelişim, sakatlık; birim testi az)
- [ ] P14 Moral, röportajlar, takım konuşmaları (kısmen: 40+ soruluk TR/EN basın bankası, devre arası konuşması; söz takibi tek maçlık)
- [ ] P14A Sade sezon sonu ve sezon özeti (çekirdek uygulandı 2026-11-26: sezon kapanışı, küme değişimi, ödül, yönetim kararı, emeklilik, sözleşme yenileme, sezon geçmişi; paylaşılabilir özet kartı yok; kalite kapısı bekliyor)
- [ ] P14B Kapalı test sürümü

**M3 — Sürüm 1.0: mağaza**
- [ ] P15 Finans, yönetim, taraftar
- [ ] P16 Transferler ve sözleşmeler
- [ ] P17 Altyapı ve tam sezon sonu
- [ ] P19 Onboarding, yardımcı, denge turu
- [ ] P20 Performans, sağlamlık, test
- [ ] P21 Mağaza hazırlığı
- [ ] P22 Gelir modeli (isteğe bağlı)

**M4 — Sürüm 1.1: içerik**
- [ ] P18 Kupa
- [ ] P18A Tesisler ve gözlemci
- [ ] P18B Senaryo modu ve isim editörü

**M5 — Online**
- [ ] P23 Online mimari (tasarım)
- [ ] P24 Motor CLI ve sunucu iskeleti
- [ ] P25 Online ligler
- [ ] P26 Online pazar, sıralama, bildirim

**M6 — Tarayıcı**
- [ ] P27 Web sürümü

**M7 — Windows**
- [ ] P28 Windows sürümü

---

## 10. Karar kaydı

| No | Tarih | Karar | Gerekçe |
|---|---|---|---|
| K01 | 2026-11-22 | İstemci Flutter + Flame | Tek kod tabanı 4 hedef; arayüz ağırlıklı oyuna uygun; tamamen komut satırından yönetilir |
| K02 | 2026-11-22 | Önce offline kariyer, sonra online | Sunucusuz hızlı çıkış; online mimari hazır tutulur |
| K03 | 2026-11-22 | Motor ve oyun kuralları saf Dart paketlerinde | Test edilebilirlik; aynı motor ileride sunucuda çalışır |
| K04 | 2026-11-22 | Kullanıcının maçı tam fizik, diğer maçlar istatistiksel | Hız; arayüz `MatchSimulator` ile değiştirilebilir |
| K05 | 2026-11-22 | Kayıt: sürümlü JSON + gzip anlık görüntü, SQLite yok | Web dahil her platformda aynı; şema migration yükü az |
| K06 | 2026-11-22 | Kod üretimi yok (`build_runner` yok) | Ajan için daha az kırılma noktası; karşılığında round-trip testleri zorunlu |
| K07 | 2026-11-22 | Bekleme zamanlayıcısı ve satın alınabilir güç yok | Referans oyunlardaki en büyük şikâyetler |
| K08 | 2026-11-22 | İsimler veri paketinde; logo, forma, fotoğraf yok | Tek dosyadan değiştirilebilirlik, hukuki risk |
| K09 | 2026-11-22 | "Az karar, büyük etki" ilkesi ve etki bütçesi (§6.1, §6.10) | Derin ama sıkmayan oyun; röportaj dahil her seçimin ölçülebilir etkisi |
| K10 | 2026-11-22 | Online taslak: ASP.NET Core + PostgreSQL + Hangfire + SignalR; motor Dart AOT CLI olarak çağrılır | Tek motor uygulaması; P23'te kullanıcıyla teyit edilecek |
| K11 | 2026-11-22 | Dikey ekran öncelikli; saha dikeyde dik, geniş ekranda yatay çizilir | Mobilde tek el kullanım |
| K12 | 2026-11-22 | Kullanıcı onayıyla kurulu Flutter 3.44.4 ve Dart 3.12.2 temel alınır. Yerel önbellekteki Riverpod 2.6.1 kullanılır. | Bu SDK ile P00 üzerinde geliştirme ve çevrimdışı derleme |
| K13 | 2026-11-22 | Kullanıcının devam talebiyle P01 ve P02 paralel önkoşul istisnası olarak geliştirildi. Sekmeler için SDK Router, model eşitliği için collection, sıkıştırma için archive kullanıldı. | Pub erişimi kapalıyken çalışan kabuk ve kayıt çekirdeği sağlamak |
| K14 | 2026-11-22 | Sezon 1 Temmuz'da başlar. OVR için pozisyona özgü ilk ağırlıklar BalanceConfig'te tanımlandı. | Takvim ve nitelik hesaplarına test edilebilir başlangıç değerleri vermek |
| K15 | 2026-11-23 | Üç adım talebiyle P03–P05 birlikte uygulandı. RNG match_engine içinde tek kaynaktan sunulur ve game_core önceki arayüzü dışa aktarır. | Dünya ve hakem için tohumlu alt akışlar, paketler arasında tek yönlü bağımlılık |
| K16 | 2026-11-23 | Yol haritası kilometre taşlarına bölündü: M1 tek maç, M2 MVP (tek lig, kapalı test), M3 sürüm 1.0, M4 sürüm 1.1, sonra online, tarayıcı, Windows (§9, §13.4) | Tek geliştirici için kapsamı daraltmak ve çekirdek vaadi erken test etmek |
| K17 | 2026-11-23 | MVP'de kariyer tek ligde oynanır; transfer, finans, terfi/düşme MVP dışıdır. Kupa, tesisler ve gözlemci sürüm 1.1'e taşındı (P18, P18A) | İlk oynanabilir sürümü küçültmek |
| K18 | 2026-11-23 | Maç içi kritik an kartı eklendi: maç başına en çok 2, 3 seçenek (§6.4) | Seçimlerin etkisini maç içinde hissettirmek; hızlı izleyen oyuncuya müdahale fırsatı |
| K19 | 2026-11-23 | Menajer itibarı, başarıya bağlı iş teklifleri ve aylık mini hedef eklendi (§6.8, P15) | Bekleme sayacı olmadan geri dönüş nedeni |
| K20 | 2026-11-23 | Sezon özeti paylaşım kartı (P14A) ve senaryo modu (P18B) eklendi (§6.12) | Organik yayılım; güç satmadan satılabilir içerik |
| K21 | 2026-11-23 | Görsel dil: sticker tarzı (lacivert zemin, krem kart, mercan vurgu, kalın kontur). P01 teması P08A'da buna çevrilir (§6.11) | Kullanıcının seçtiği tasarım yönü; chibi karakterlerle aynı dil |
| K22 | 2026-11-23 | Oyuncu görseli: hazır chibi kafa havuzu ve `avatarId`. Maçta oyuncular disk kalır. Katmanlı avatar ertelendi | Görsel modeller katmanları hizalı üretemiyor; havuz yöntemi çalışıyor |
| K23 | 2026-11-23 | Özel ikon seti kullanılır (`app/assets/icons/`); hazır ikon yalnızca geçici | Tasarımın kimliğini ikonlar taşıyor |
| K24 | 2026-11-23 | Online ilk sürümde canlı maç içi müdahale yok. İstemci sunucunun kare kaydını oynatır; yalnızca tohumla yeniden hesaplama yapılmaz | Platformlar arası kayan nokta farkı farklı skor üretebilir; gerçek zamanlı sunucu maliyeti |
| K25 | 2026-11-23 | P05A'da Flutter güncel kararlıya (hedef en az 3.50) ve paketler güncel sürümlere yükseltilir; go_router ve güncel Riverpod'a geçilir; model eşitliğinde `collection` kalır, equatable'a geçilmez. K12 ve K13'teki geçici tercihlerin yerini alır | Kod azken yükseltme ucuz; çalışan eşitlik çözümünü değiştirmenin faydası yok |
| K26 | 2026-11-23 | Kodlama ajanı tam erişimli ortamda çalıştırılır (ağ, yerel soket, Git). P09'dan önce P05A zorunludur (§13.1) | Flame ağ olmadan kurulamıyor; Git olmadan geri alma yok |
| K27 | 2026-11-26 | Maçın oyunculara etkisi `game_core` içinde tek yerden işlenir: `MatchReport` (kondisyon, kartlar, goller) → `applyMatch`. Motor maçında rapor motorun olaylarından, hızlı simülasyonda zarla üretilir. Sakatlık maç sonrasında `game_core` zarıyla belirlenir; motor maç içinde sakatlık tetiklemez | Kullanıcı maçı kariyere yalnızca skoru taşıyordu; kart, ceza ve yorgunluk kayboluyordu. Motora dokunmadan iki maç yolu aynı kurala bağlandı |
| K28 | 2026-11-26 | Ceza kuralı: sezonda 4. sarı kart 1 maç, çift sarıdan kırmızı 1 maç, doğrudan kırmızı 2 maç. Sarı kart sayacı sezon başında sıfırlanır | Sade ve tahmin edilebilir; seçimlerin (sert pres) bedeli olur |
| K29 | 2026-11-26 | Her kulüp her gün sonunda maç kâğıdını doldurabilir durumda tutulur: 20 uygun oyuncu ve bir kaleci yoksa altyapıdan oyuncu çağrılır (`ensureDepth`). Yeni oyuncunun adı kadrodaki adların yeniden birleşimidir. Sezon sonunda 30'u aşan kadrolarda en zayıf saha oyuncuları bırakılır | Sakatlık ve ceza birikince `bestLineup` hata veriyor, maç oynanamıyor ve kariyer kilitleniyordu |
| K30 | 2026-11-26 | MVP sezon devri: süresi biten sözleşmeler 1–3 yıl otomatik yenilenir, 35+ yaş emekli olabilir (38'de kesin) ve yerine aynı mevkide altyapı oyuncusu gelir. Sponsor her sezon yeniden seçilir. Yönetim güveni hedef–sıra farkına göre güncellenir, yeni sezon 35'in altında başlamaz | Transfer ve sözleşme pazarlığı M3'te (P16); MVP'de sezonun devam edebilmesi yeterli |
| K31 | 2026-11-26 | Kayıt şemasına eklenen alanlar varsayılan değerle okunur (`Player.yellowCards`, `Competition.country/tier/promote/relegate`, `World.history`); kayıt sürümü 1 kalır | `marketValue` ile kurulan desen; geçiş (migration) yalnızca alan anlamı değişince yazılır |

---

## 11. Bilinen sorunlar, teknik borç, BLOCKED

BLOCKED: P00 kabul kontrolleri için paket ve sistem erişimi eksik. | Denenen: pub.dev adı çözülemedi. Yerel önbellekte go_router ve Flame yok. Flutter widget testlerinde localhost soketi, Android Gradle derlemesinde kilit soketi, iOS derlemesinde Xcode ve Swift önbelleklerine yazma engellendi. CoreSimulator servisine bağlanılamadı. Git depo kökünde .git oluşturamadı. | Kullanıcıdan istenen: Paket indirmeye, yerel test soketlerine, mobil araçlara ve proje Git dizinine erişim sağlayan geliştirme ortamı.

P00–P02 için açık işler: erişim geldiğinde kabuğu go_router'a taşı, Flame ve equatable bağımlılıklarını çöz, standart kalite kapısını ve Chrome RNG testini çalıştır, mobil debug derlemesini ve emülatörde dil geçişini doğrula. Git dizini yazılabilir olunca commit oluştur.

Flutter widget testlerinin sekizi, localhost bağlantısı gerektirmeyen doğrudan flutter_tester çalıştırmasında geçti. Chrome kurulu. Standart dart test -p chrome, test HTTP sunucusunun soketini açamadı. Aynı RNG referans dizisi ayrıca dart2js çıktısında Node ile doğrulandı.

P03–P05 paket testleri ve doğrudan Flutter testleri geçti. Standart kalite kapısı başarılı olarak işaretlenmedi. Flutter test sunucusu için localhost soketi ve commit için Git dizinine yazma izni gerekiyor.

**Güncel kontrol (2026-11-26):** standart `dart run tool/check.dart --full` başarılı. Önceki kaynaklar `_yedek/2026-11-26-kod-oncesi.tar.gz` içinde.

**Kod denetimi bulguları (2026-11-26)** — öncelik sırasıyla, açık olanlar:

1. Standart kalite kapısı geçti. Git deposu kurulumu P05A kapsamında açık.
2. Motor–çekirdek sınırı metin anahtarlı: nitelikler, taktik ayarları, mevki ve duran top görevlileri `Map<String, …>` ile geçer; yanlış anahtar sessizce varsayılana düşer. Tipli hale getir (P07 kapsamı).
3. Sihirli sayılar: `brain.dart` (karar puanları), `match.dart` (`rating`, `resolveTackle`), `career.dart` (`QuickSimulator`, yayın geliri, sponsor primi), `management.dart` (idman kazancı, bilet), `world_generator.dart`. `EngineConfig` değerleri `static const` olduğu için kalibrasyonda örnek başına ayarlanamaz (§4.3 ihlali).
4. `World.office` tipsiz bir JSON torbası (bilet, sponsor, gelir günlüğü, basın sayaçları, ön ayarlar, hız). Tipli modele taşı; taşırken kayıt geçişi yaz.
5. `advanceDay` tek büyük fonksiyon (fikstür, finans, moral, idman, güven). Bölünmeli; kariyer ve yönetim kuralları için birim testi az (2026-11-26'da 5 test eklendi).
6. `QuickSimulator` taktikleri yok sayar, yalnızca ilk 11 gücüne bakar; kullanıcı maçı ile YZ maçı farklı modelle oynanır (P10 kalibrasyon ölçütü açık).
7. Duran toplar kaba: motor yeniden başlatmada topu kendisi içeri vurur. Maç içi sakatlık tetiklenmez (K27).
8. Maç ve kariyer ekranları prototip: açılır listeler, oyuncu kimliği etiket olarak görünür, sabit renkler, virgülle bölünen çeviri dizileri, `features/<ad>/{presentation,application}` ayrımı yok (kural widget içinde). P08A ve P09/P11/P12 kabul ölçütleri açık.
9. Kullanıcı maçtan çıkarsa maç oynanmamış sayılır ve aynı tohumla yeniden oynanabilir (sonuç beğenilmezse tekrar). Geri tuşunu kapat veya çıkışı hükmen yenilgi say.
10. `Player.form` hiçbir yerde güncellenmiyor ve kullanılmıyor. Gol ve asist `MatchReport` içinde üretiliyor ama saklanmıyor (gol krallığı yok).
11. Sezon arası (son maç → 1 Temmuz) maaş ve yayın geliri işlenmiyor; kupa fikstürü üretilmiyor (P18).
12. Gelen kutusu ve karar kartı modeli yok; basın söz takibi tek maçla sınırlı.

**Kullanıcıdan beklenen girdiler**

| No | Girdi | Ne zaman gerekli |
|---|---|---|
| A1 | Değiştirilmiş kulüp ve oyuncu isim listesi (yoksa kurgusal paket kullanılır) | P03'ten sonra herhangi bir an (PX6) |
| A2 | Uygulama adı ve paket kimliği | P21 |
| A3 | Apple ve Google geliştirici hesapları, imza anahtarları | P21 |
| A4 | Gelir modeli onayı | P22 |
| A5 | Online sunucu teknolojisi teyidi | P23 |
| A6 | Tam erişimli geliştirme ortamı: ajanın ağa, yerel soketlere, SDK önbelleğine ve `.git` dizinine erişimi | P05A (en kısa zamanda) |
| A7 | `docs/design/DESIGN.md` (ChatGPT; `docs/design/chatgpt-gorsel.md` 7. adım) | P08A |
| A8 | Kalan görseller: oyuncu kafaları 3–8. sayfa, menajerler, yardımcı antrenör, muhabir (Gemini); stadyum görseli (ChatGPT). Liste §13.3 | P08A, P11, P14 |
| A9 | Kapalı test için Apple Developer hesabı (isteğe bağlı; yoksa yalnızca Android) | P14B |

---

## 12. Geliştirme günlüğü

En yeni girdi en üstte. Şablon:

```
### YYYY-AA-GG — <Prompt no ve adı>
- Yapılan: <2–5 madde>
- Dosyalar: <ana klasör veya dosyalar>
- Kalite: check <yeşil/kırmızı>, <test sayısı> test
- Karar/sapma: <varsa K no, yoksa "yok">
- Sıradaki: <prompt no>
```

### 2026-11-30 — Kariyerde tam puan tablosu
- Ana sayfadaki puan özeti üzerinden iki ligin tam sıralamasına erişilir. Ekran menajerin liginde açılır ve kendi kulübünü vurgular. Kulübe dokununca galibiyet, beraberlik, mağlubiyet ve gol toplamları gösterilir.
- Sıralama, puan ve averaj mevcut kariyer verilerinden okunur. 360 piksel genişlikte kariyerden giriş, ikinci ligden birinci lige geçiş ve maç sonrası takım detayları arayüz testiyle doğrulanır.

### 2026-11-30 — Lig gol kralı ve asist lideri
- Lig özeti ve kariyer geçmişi, sezonun en çok gol atan ve asist yapan oyuncularını kulüp kısaltmalarıyla gösterir. Eşitlikte ödül paylaşılır. Geçmiş kayıtlar sezon devrinden önce alınır.
- Hızlı simülasyonda gollerin %70'ine ayrı bir tohumlu akışla asist atanır. Golcü dışındaki ilk 11 oyuncuları pas niteliklerine göre seçilir. Eski sezon kayıtlarına geriye dönük ödül atanmaz.

### 2026-11-30 — GitHub için kaynak paketi ve oynanabilir web derlemesi
- Dağıtım menüsünden kariyer ve hızlı maça girilir. Oyuncu detayında sezonun gol ve asistleri gösterilir. Sayaçlar kayıtla saklanır ve yeni sezon açılışında sıfırlanır. Eski kayıtlar sayaçları sıfırdan başlatır.
- README kurulum ve web derleme adımlarını içerir. GitHub Actions push ve pull request için tam kontrol ile web derlemesini çalıştıracak şekilde yapılandırıldı.
- Temiz kaynak kopyasında kilitli bağımlılıklar kuruldu. Statik analiz ve 76 test geçti, web release derlendi. Mobil mağaza paketleri doğrulanmadı.

### 2026-11-29 — Kariyer başlangıcında lig ve kulüp adları
- Varsayılan pakette Türkiye 1. Lig ve Türkiye 2. Lig için şehir veya semt temelli 36 kulüp adı ve maç kısaltması kullanılır. Yeni kariyer, fikstür ve puan tablosu aynı adları kullanır. Önceki kayıtlar içerdikleri adlarla devam eder.

### 2026-11-29 — P11 süreli sponsor kararı
- Menüdeki üç sponsor teklifinin yanıt süresi yedi oyun günüdür. Son gün dahil menajer seçim yapabilir. Son gün geçince yardımcı sabit gelir teklifini kabul eder. Gelen kutusu sonucu gösterir.
- Son tarih ve seçimi kimin yaptığı kayıtta korunur. Önceden sponsor seçilmiş kayıtların sözleşmesi devam eder. Açık teklifi olan eski kayıtlarda yedi günlük süre mevcut oyun gününden başlar. Yeni sezonda teklif yenilenir.
- Regresyon testi son gün verilen yanıtı, süre dolumunu, kayıt yüklemeyi ve ücretin iki kez ödenmemesini denetler.

### 2026-11-29 — P11 gelen kutusu ve kayıt güvenliği
- Kariyer ana sayfasında yönetilen kulübün bu sezonki maçları, en yeni sonuç önce gösterilir. Okunma durumu fikstürle kaydedilir. Eski kayıtlardaki tamamlanmış maçlar okunmamış olarak açılır. Sponsor seçimi gelen kutusundan da yapılabilir.
- Otomatik kayıt yazılırken arka plana geçişin eski veriyi aynı yuvaya yazması önlendi. Kayıtlı kariyere dönerken yeni bir önizleme dünyası üretilmez.
- Fikstür filtreleme ve kayıt gidiş dönüşü için çekirdek kural testi, gecikmeli kayıt sırasında arka plana geçiş için Flutter arayüz testi eklendi.
- Açık: son tarihi ve otomatik yanıtı olan karar kartları.

### 2026-11-26 — P11 kariyer başlangıcı
- Teknik direktör adı ve üç portre arasından seçim, ardından lige göre kulüp kartları. İlk 11 gücü ve yönetim hedefi oyun çekirdeğinden gelir. Dünya ayarlarında değiştirilen tohum, hem önizleme hem kariyer için kullanılır.
- Portre, menajerin basın imajından bağımsız kaydedilir. Eski kayıtlar ilk portreyle açılır. Türkçe ve İngilizce metinler eklendi.
- Tam kontrol geçti: 32 çekirdek, 14 maç motoru, 18 araç ve 9 arayüz testi. Yeni arayüz testi ikinci lig seçimini ve kayıt gidiş dönüşünü kapsar.
- Açık: P11 gelen kutusu ve karar kartları.

### 2026-11-26 — Kod denetimi; P10/P13/P14A çekirdek tamamlama
- Yapılan: Tüm kod okundu, bulgular §11'e yazıldı, §9 gerçek duruma getirildi. `MatchReport` ile maçın oyunculara etkisi tek yerden işleniyor (kondisyon, sarı/kırmızı kart, ceza, maç sonrası sakatlık); kullanıcı maçı artık motorun olaylarını kariyere taşıyor. YZ kulüpleri her maçta en iyi uygun 11'i seçiyor. `ensureDepth` altyapıdan oyuncu çağırarak kadro yetersizliğinden doğan kilitlenmeyi kapatıyor. Sezon devri eklendi (`startNextSeason`): küme değişimi, ödül, yönetim kararı, emeklilik, sözleşme yenileme, yeni fikstür, sezon geçmişi. Haftalık güven hesabındaki bir gün geriden gelen sıra ve boş basın havuzunda sıfıra bölme düzeltildi. Kariyer ekranına sezon özeti, yeni sezon düğmesi, sezon geçmişi ve kadro listesinde sakatlık/ceza/sarı kart bilgisi eklendi.
- Dosyalar: `packages/game_core/lib/src/{match_report,season}.dart` (yeni), `career.dart`, `management.dart`, `balance.dart`, `players.dart`, `competitions.dart`, `world_generator.dart`; `app/lib/features/career/career_screen.dart`, `app/lib/l10n/*`; `tools/test/career_rules_test.dart` (yeni), `packages/game_core/test/domain_test.dart`
- Kalite: check çalıştırılamadı (ortamda Dart yok). Yalnızca sözdizimi denetlendi. 5 yeni test + 1 gidiş-dönüş testi yazıldı, çalıştırılmadı (§11)
- Karar/sapma: K27–K31. `l10n` üretilmiş dosyaları elle güncellendi; `flutter gen-l10n` aynı çıktıyı yeniden üretir
- Sıradaki: `dart format` + `dart run tool/check.dart` ile doğrula ve düzelt; sonra P05A

### 2026-11-23 — Plan revizyonu: kilometre taşları ve gereksinimler
- Yapılan: Dış inceleme (`GEMINI_INCELEME.md`) değerlendirildi. Yol haritası kilometre taşlarına bölündü, ilk sürüm kapsamı daraltıldı. Kritik an kartı, menajer itibarı, mini hedef, sezon özeti kartı ve senaryo modu tasarıma eklendi. Görsel dil (§6.11), uzun vadeli motivasyon (§6.12) ve gereksinimler (§13) yazıldı. PROMPTS.md'ye P05A, P08A, P14A, P14B, P18A, P18B eklendi; P09, P10, P11, P12, P15, P16, P17, P18, P19, P22, P25 güncellendi.
- Dosyalar: `INSTRUCTIONS.md`, `PROMPTS.md`
- Kalite: kod değişikliği yok
- Karar/sapma: K16–K26
- Sıradaki: P05A (tam erişimli ortamda). Erişim sağlanana kadar P06–P08 sürdürülebilir; P09, P05A ve P08A'yı bekler.

### 2026-11-23 — P03 dünya üretimi, P04 fizik, P05 maç kuralları
- Yapılan: Çevrimdışı veri paketi, doğrulayıcı, deterministik kadro/dünya üretimi ve CLI. Üretilen kadrolar fizik ve hakem motoruna bağlandı. Duran toplar, saat, kartlar, değişiklikler, sakatlıklar ve maç olayları için betikli testler eklendi.
- Dosyalar: `app/assets/data/default_tr/`, `app/lib/infrastructure/data_pack_loader.dart`, `packages/game_core`, `packages/match_engine`, `tools/bin`, `tools/test`, `tool/check.dart`.
- Kalite: 51 Dart testi ve doğrudan Flutter test motorunda 8 widget testi geçti. Biçim ve analiz temiz. Web release derlendi ve beş JSON dosyası çıktıya dahil edildi. Standart flutter test yerel soket izninde durdu. Git başlatma yazma izninde engellendi.
- Ölçüm: `dart run tools/bin/data_gen.dart 1` ile 450 + 432 oyuncu, ortalama OVR 69,2 / 43,9. Isıtılmış boş fizik döngüsünde 23 disk ve 16.200 tick 17,8 ms. Betikli 2.000 tick durum karması `50591160`.
- Karar/sapma: K15. Kadro dizilişi, canlı oyun süresi ve oluşan skor motor testinde doğrulandı. Oyuncuların otonom kararları P06 kapsamındadır.
- Sıradaki: P06 temel oyuncu YZ.

### 2026-11-22 — P01 uygulama kabuğu ve P02 alan modeli
- Yapılan: Beş sekme, üç genişlik düzeni, iki tema, iki dil ve geliştirme galerisi bağlandı. Saf Dart kariyer modelleri, tohumlu RNG, OVR ve efektif nitelik hesabı ile gzip kayıt eklendi.
- Dosyalar: `app/lib/{app,features/shell,shared,l10n}`, `app/test/`, `packages/game_core/`, `pubspec.lock`.
- Kalite: Biçim ve analiz temiz, web release derlemesi başarılı. 34 Dart testi geçti. İki kulüplü dünya, kadro, taktik ve idman planı ile geri yüklendi. Sekiz widget testi doğrudan Flutter test motorunda geçti (360, 600 ve 1280 genişlik, yazı ölçeği 1.0 ve 1.3). Standart kalite kapısı widget test sunucusunda engellendi. Chrome ve Git engelleri §11'de.
- Karar/sapma: K13, K14.
- Sıradaki: P00–P02 kabul açıklarını kapat, ardından P03 kurgusal veri paketi ve dünya üretimi.

### 2026-11-22 — P00 proje iskeleti
- Yapılan: Dört hedef için Flutter şablonu, iki saf Dart paketi ve CLI paketi oluşturuldu. Türkçe varsayılan ekran, İngilizce dil geçişi, sürüm metni, Riverpod ve logging bağlandı.
- Dosyalar: `app/`, `packages/`, `tools/`, `tool/check.dart`, workspace ve ajan yönergeleri.
- Kalite: Bağımlılıklar çevrimdışı çözüldü. Web release derlemesi, biçim ve statik analiz başarılı. Dört Dart testi geçti. İki widget testi ortam izni nedeniyle başlayamadı. Mobil ve Git engelleri §11'de.
- Karar/sapma: K12. go_router kurulana kadar tek ekran MaterialApp.home üzerinden açılıyor.
- Sıradaki: P00 kabul kontrolleri

### 2026-11-22 — P00 araç zinciri kontrolü
- Yapılan: Kurulu araçların sürümleri doğrulandı. P00 ilk maddede durdu.
- Dosyalar: `INSTRUCTIONS.md`
- Kalite: `dart run tool/check.dart` SDK önbelleğine yazma izni olmadığı için başlayamadı. Proje iskeleti ve kontrol betiği henüz oluşturulmadı. Çalıştırılan test sayısı 0.
- Karar/sapma: yok
- Sıradaki: P00 proje iskeleti

### 2026-11-22 — Planlama
- Yapılan: referans oyunlar ve teknoloji seçenekleri araştırıldı; stack, mimari, tasarım ilkeleri ve yol haritası yazıldı; `PROMPTS.md` ve bu dosya oluşturuldu.
- Dosyalar: `INSTRUCTIONS.md`, `PROMPTS.md`
- Kalite: kod yok
- Karar/sapma: K01–K11
- Sıradaki: P00

---

## 13. Gereksinimler

### 13.1 Geliştirme ortamı

| Gereksinim | Neden | Durum |
|---|---|---|
| Ajan tam erişimle çalışır: ağ (pub.dev), yerel soketler, SDK önbelleğine ve proje içinde `.git` dizinine yazma | Paket indirme, `flutter test`, commit | Eksik (§11) |
| Yerel Git deposu | Geri alma, adım başına commit | Yok |
| Flutter kararlı, hedef en az 3.50 | Güncel paket uyumu (K25) | Kurulu: 3.44.4 |
| `flame`, `go_router`, güncel Riverpod | Maç görünümü, yönlendirme | Kurulum bekliyor |
| Xcode + iOS simülatörü, Android SDK + emülatör | Mobil derleme ve doğrulama | Doğrulanmadı |
| Chrome | Web derlemesi, RNG web testi | Kurulu |
| Windows makinesi veya CI | Yalnızca M7 | Gerekli değil |

### 13.2 Hesap ve servis

| Gereksinim | Ne zaman |
|---|---|
| Apple Developer hesabı | M2'de TestFlight için isteğe bağlı, M3'te zorunlu |
| Google Play Console hesabı | M3 |
| Gizlilik politikasının yayınlanacağı adres | M3 |
| Reklam ve satın alma ürün kimlikleri | M3, yalnızca P22 yapılırsa |
| Sunucu, alan adı, veritabanı, bildirim anahtarları | M5 |

### 13.3 İçerik ve görsel varlıklar

| Varlık | Kaynak | Gerektiği adım | Durum |
|---|---|---|---|
| Ana sayfa mockup'ı | ChatGPT | P08A | Hazır (`docs/design/`) |
| `DESIGN.md` (renk, yazı, ölçü) | ChatGPT | P08A | Eksik |
| Taktik ve Maç ekranı mockup'ı | ChatGPT | P09, P12 (isteğe bağlı) | Eksik |
| İkon sayfaları (40 ikon) | ChatGPT | P08A | Hazır (`generated_images/`) |
| Stadyum görseli | ChatGPT | P11 | Eksik |
| Chibi stil sayfası | Gemini | — | Hazır (`docs/design/avatars/`) |
| Oyuncu kafaları, 8 sayfa (72 kafa) | Gemini | P08A (en az 4 sayfa), P12 | 2 / 8 |
| Menajer avatarları | Üretilmiş portreler | P11 | Hazır, 3 portre |
| Yardımcı antrenör ve muhabir | Gemini | P14 | Eksik |
| Röportaj soru bankası (en az 40 soru, TR + EN) | Ajan yazar, kullanıcı okur | P14 | Eksik |
| Mini hedef şablonları (en az 10) | Ajan yazar | P15 | Eksik |
| Ses efektleri (lisansı açık) | — | P19 | Eksik |
| Uygulama ikonu, açılış ekranı, mağaza görselleri | ChatGPT | P21 | Eksik |
| Değiştirilmiş isim listesi | Kullanıcı | İsteğe bağlı (PX6) | Eksik |

Diğer ekranların mockup'ı şart değildir: ortak bileşenler hazır olunca ekranlar doğrudan kodda kurulur.

### 13.4 Kilometre taşı kabul ölçütleri

**M1 — Tek maç**
- Telefonda iki kurgusal kulüp arasında maç baştan sona izlenir.
- Duraklatıp oyuncu değişikliği ve taktik ayarı yapılır, etkisi sahada görülür.
- §6.10 kalibrasyon ve karar etkisi hedefleri tutar (veya sapma kararla kayıtlıdır).
- Maç ekranı sticker temasıyla çizilir.

**M2 — MVP**
- Yeni kariyer → tek ligde tam sezon → sezon özeti → ikinci sezon başlar.
- Kadro, taktik, idman, moral, röportaj, takım konuşması ve kritik an kartı çalışır.
- Kayıt ve yükleme güvenilirdir; uygulama kapanıp açılınca kaldığı yerden sürer.
- Yardımcı açıkken iki maç arası en çok 3 dokunuş.
- 5–10 kişiye dağıtılabilir test paketi vardır.
- Yanıtlanacak soru: test edenler kararlarının sonucu değiştirdiğini hissediyor mu, ikinci sezona başlıyor mu?

**M3 — Sürüm 1.0**
- Finans, yönetim (mini hedef, itibar, iş teklifi), transfer ve sözleşme, altyapı.
- İki kademe, terfi ve düşme; 20 sezonluk simülasyonda dünya sağlıklı kalır.
- Onboarding, performans hedefleri (P20), mağaza gereksinimleri (P21).

**M4 — Sürüm 1.1**
- Kupa, tesisler, gözlemci, senaryo modu, isim editörü.

**M5–M7:** online ligler, tarayıcı sürümü, Windows sürümü.

### 13.5 Kalite gereksinimleri

| Konu | Gereksinim |
|---|---|
| Çevrimdışı | M1–M4 ağ olmadan eksiksiz çalışır |
| Performans | §6.9 maç bütçesi; kayıt ≤ 400 ms, yükleme ≤ 1.5 sn, gün ilerletme ≤ 300 ms, maç 60 fps (P20 ölçer) |
| Kayıt güvenliği | Her gün ilerlemesinde otomatik kayıt; bozuk kayıt çökme yaratmaz; sürüm geçişleri testli |
| Erişilebilirlik | Yazı ölçeği 1.3, dokunma hedefi 48 dp, forma renklerinde yeterli kontrast |
| Yerelleştirme | Görünen her metin TR + EN |
| Gizlilik | M1–M4'te kişisel veri toplanmaz; analitik yalnızca açık onayla |
| Uygulama boyutu | Görseller dahil 100 MB altı hedeflenir (P08A ve P20 ölçer) |
| Fikri mülkiyet | §7 ve §6.11 |
