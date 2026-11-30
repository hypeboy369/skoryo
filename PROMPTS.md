# Skoryo — Geliştirme Promptları

Kurallar, teknoloji yığını, oyun tasarımı ve günlük `INSTRUCTIONS.md` dosyasındadır. İki dosya proje kökünde birlikte durur.

## Kullanım

1. Promptları Harita'daki sırayla ver (numara sırası değil); her prompt ayrı bir oturumdur. Kabul kriterleri sağlanmadan sonrakine geçme.
2. Kod bloğunun tamamını kopyalayıp yapay zekâya yapıştır. Ajan önce `INSTRUCTIONS.md` dosyasını okur, iş bitince aynı dosyayı günceller.
3. Ajan `BLOCKED` yazarsa istenen bilgiyi ver ve "devam et" de.
4. Bir prompt tek oturuma sığmazsa: "İkiye böl, ilk yarıyı bitir, kaldığın yeri INSTRUCTIONS §9'a yaz" de.
5. Model seçimi: P04–P08, P16 ve P23 için en güçlü modeli kullan. Diğerleri hızlı modelle yürür.
6. Ajanı tam erişimle çalıştır (ağ, yerel soketler, Git). Kısıtlı ortamda paket inmez, testler ve commit çalışmaz (INSTRUCTIONS §13.1).

## Harita

Yapılış sırası yukarıdan aşağıya. Kilometre taşlarının kabul ölçütleri INSTRUCTIONS §13.4'tedir.

| Sıra | No | Prompt | Kilometre taşı |
|---|---|---|---|
| 1 | P00 | Proje iskeleti | M0 Temel |
| 2 | P01 | Tasarım sistemi ve uygulama kabuğu | M0 Temel |
| 3 | P02 | Alan modeli | M0 Temel |
| 4 | P03 | Veri paketi ve dünya üretici | M1 Tek maç |
| 5 | P04 | Fizik çekirdeği | M1 Tek maç |
| 6 | P05 | Kurallar ve duran toplar | M1 Tek maç |
| 7 | P05A | Ortam onarımı ve kabul kapanışı | M0 Temel (en kısa zamanda, P09'dan önce zorunlu) |
| 8 | P06 | Oyuncu YZ 1: temel futbol | M1 Tek maç |
| 9 | P07 | Oyuncu YZ 2: nitelikler, taktikler, çarpanlar | M1 Tek maç |
| 10 | P08 | Kalibrasyon, benchmark, replay | M1 Tek maç |
| 11 | P08A | Görsel dil: sticker tema, ikonlar, avatarlar | M1 Tek maç |
| 12 | P09 | Maç ekranı | M1 Tek maç |
| 13 | P10 | Takvim, lig, hızlı simülasyon | M2 MVP |
| 14 | P11 | Yeni kariyer, ana sayfa, kayıt, gelen kutusu | M2 MVP |
| 15 | P12 | Kadro ve taktik ekranları | M2 MVP |
| 16 | P13 | İdman, gelişim, sakatlık | M2 MVP |
| 17 | P14 | Moral, röportajlar, takım konuşmaları | M2 MVP |
| 18 | P14A | Sade sezon sonu ve sezon özeti | M2 MVP |
| 19 | P14B | Kapalı test sürümü | M2 MVP |
| 20 | P15 | Finans, yönetim, taraftar | M3 Sürüm 1.0 |
| 21 | P16 | Transferler ve sözleşmeler | M3 Sürüm 1.0 |
| 22 | P17 | Altyapı ve tam sezon sonu | M3 Sürüm 1.0 |
| 23 | P19 | Onboarding, yardımcı, denge turu | M3 Sürüm 1.0 |
| 24 | P20 | Performans, sağlamlık, test | M3 Sürüm 1.0 |
| 25 | P21 | Mağaza hazırlığı | M3 Sürüm 1.0 |
| 26 | P22 | Gelir modeli (isteğe bağlı) | M3 Sürüm 1.0 |
| 27 | P18 | Kupa | M4 Sürüm 1.1 |
| 28 | P18A | Tesisler ve gözlemci | M4 Sürüm 1.1 |
| 29 | P18B | Senaryo modu ve isim editörü | M4 Sürüm 1.1 |
| 30 | P23 | Online mimari (tasarım) | M5 Online |
| 31 | P24 | Motor CLI ve sunucu iskeleti | M5 Online |
| 32 | P25 | Online ligler | M5 Online |
| 33 | P26 | Online pazar, sıralama, bildirim | M5 Online |
| 34 | P27 | Web sürümü | M6 Tarayıcı |
| 35 | P28 | Windows sürümü | M7 Windows |
| — | PX1–PX6 | Yardımcı promptlar (hata, yeni özellik, refactor, senkron, denge, isim paketi) | her zaman |

Dosyadaki başlık sırası numaraya göredir; P18 dosyada P19'dan önce durur ama P22'den sonra yapılır.

---

# Faz 0 — Kurulum

## P00 — Proje iskeleti

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P00 — Proje iskeleti.

YAPILACAKLAR
1. Araç zincirini doğrula: flutter --version (en az 3.44.4), dart --version (en az 3.12.2), git. Eksik veya eskiyse BLOCKED.
2. Depo kökünde pub workspace kur (INSTRUCTIONS §3.1 yapısı):
   - packages/match_engine ve packages/game_core: saf Dart paketleri, Flutter bağımlılığı yok.
   - app: flutter create --org com.skoryo --project-name skoryo --platforms=ios,android,web,windows app
   - tools: Dart CLI paketi, bin/ şimdilik boş.
3. Lint: saf Dart paketlerinde lints, app'te flutter_lints. Kökte tek analysis_options.yaml; strict-casts, strict-inference, strict-raw-types açık.
4. tool/check.dart yaz: sırayla dart format --set-exit-if-changed, analiz (paketler, tools, app), dart test (her paket), flutter test (app). Biri başarısızsa sıfırdan farklı çıkış kodu döner. --full bayrağını tanısın (şimdilik ek iş yapmaz).
5. app: Riverpod (ProviderScope), go_router, gen-l10n (ARB: tr varsayılan, en) ve logging kurulu olsun. Tek ekran: uygulama adı, sürüm, dil değiştirme düğmesi. Tüm metinler ARB'den gelir. UI kiti için flutter create şablonunun ürettiği importu kullan (INSTRUCTIONS §2).
6. Kalite kapısı uçtan uca çalışsın diye her pakette en az bir gerçek test olsun.
7. Kökte AGENTS.md ve CLAUDE.md oluştur. İkisi de yalnızca şunu söyler: "Bu projede çalışmadan önce INSTRUCTIONS.md dosyasını oku ve §0 protokolünü uygula."
8. .gitignore, 5 satırlık README.md (nedir, nasıl çalışır, kalite kapısı komutu), git init, ilk commit.
9. INSTRUCTIONS §2 tablosundaki "Sabitlenen sürüm" sütununu pubspec.lock'taki gerçek sürümlerle doldur.

KAPSAM DIŞI: oyun mantığı, tema, ek ekranlar.

KABUL KRİTERLERİ
- dart run tool/check.dart yeşil.
- Uygulama iOS simülatöründe veya Android emülatöründe açılıyor, dil TR ve EN arasında değişiyor.
- flutter build web ve en az bir mobil debug derlemesi hatasız.
- packages/ altında hiçbir dosya Flutter veya dart:io import etmiyor.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P01 — Tasarım sistemi ve uygulama kabuğu

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P01 — Tasarım sistemi ve uygulama kabuğu. Önkoşul: P00.

YAPILACAKLAR
1. Tema: koyu tema varsayılan, açık tema da çalışsın. Renk, yazı ve boşluk belirteçleri tek yerde. Vurgu rengi saha yeşili. Takım renkleri için ayrı palet tipi (ana + ikincil renk).
2. Uygulama kabuğu: alt gezinme çubuğunda 5 sekme: Ana Sayfa, Kadro, Taktik, Transfer, Kulüp. Genişlik 600 ve üzerinde yan ray, 1024 ve üzerinde ray + iki sütunlu içerik.
3. Üst bar: kulüp rozeti, oyun tarihi, bütçe ve "Devam" düğmesinin yeri (şimdilik sahte veriyle).
4. go_router ile kabuk rotası ve her sekme için yer tutucu ekran.
5. Ortak bileşenler (app/lib/shared): ClubBadge (2 renk + baş harften üretilir, görsel dosya yok), PlayerRow (pozisyon etiketi, isim, OVR, kondisyon ve moral göstergesi), AttributeBar, StatTile, SectionCard, SegmentedSetting (seçenek + altında tek satır takas açıklaması), DecisionCard (başlık, metin, 3 seçenek, her seçenekte etki ipucu ikonları, "Yardımcıya bırak" bağlantısı), EmptyState, ConfirmDialog.
6. Yalnızca debug derlemesinde açılan /dev/gallery ekranı: tüm bileşenleri sahte veriyle gösterir.

KAPSAM DIŞI: gerçek veri, oyun mantığı.

KABUL KRİTERLERİ
- Widget testleri: her bileşen 360x640 ve 1280x800'de, yazı ölçeği 1.0 ve 1.3'te taşma olmadan çiziliyor.
- Kabuk üç kırılım noktasında doğru gezinme biçimini gösteriyor (test var).
- Kod içinde gömülü kullanıcı metni ve sabit renk yok.
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Faz 1 — Model ve veri

## P02 — Alan modeli

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P02 — game_core alan modeli. Önkoşul: P01.

YAPILACAKLAR (packages/game_core, saf Dart)
1. Rng: tohumlu, 32-bit aritmetikle çalışan üreteç. Metotlar: nextInt, nextDouble, chance(p), pick, weightedPick, normal(mean, sd), fork(label). Aynı tohum aynı diziyi verir; fork edilen akışlar birbirini etkilemez.
2. Temel tipler: tipli kimlikler (PlayerId, ClubId, CompetitionId), GameDate (gün tabanlı, hafta ve sezon hesapları), Money (tamsayı).
3. Modeller (INSTRUCTIONS §6.3–§6.8'e birebir uy): Position, PlayerAttributes (9 + 3 nitelik), Personality, Player (kimlik, isim, doğum tarihi, uyruk, pozisyonlar, nitelikler, gizli değerler, kondisyon, moral, form, sakatlık, ceza), Contract (maaş, bitiş, rol vaadi), Tactic (diziliş, 6 ayar, sorumlular), Lineup (11 + 9 yedek), TrainingPlan (odak, yoğunluk, en çok 3 bireysel program), Club (isim, kısa isim, renkler, itibar, bütçe, tesis seviyeleri, taraftar desteği, yönetim güveni, taktik uyumu, kadro), Manager (isim, imaj profili), Competition, Season, Fixture, MatchSummary, LeagueTableRow, World (kök), SaveGame (saveVersion, üst veri, World).
4. Hesaplar: pozisyona göre OVR ağırlıkları; pozisyon uyumu çarpanı (-%5, -%12, -%25); efektif nitelik fonksiyonu (INSTRUCTIONS §6.10 çarpanları).
5. BalanceConfig: kariyer tarafındaki tüm sabitler tek sınıfta, INSTRUCTIONS §6'daki değerlerle.
6. Serileştirme: her modelde toJson/fromJson. SaveCodec: World -> JSON -> gzip bayt ve tersi. Migration zinciri iskeleti (v1 için işlem yok).

KAPSAM DIŞI: dünya üretimi, simülasyon, arayüz.

KABUL KRİTERLERİ
- Her model için gidiş-dönüş testi (nesne -> JSON -> nesne eşit).
- Rng: aynı tohum aynı dizi; fork bağımsızlığı testi. Chrome kuruluysa aynı test dart test -p chrome ile de geçiyor; kurulu değilse INSTRUCTIONS §11'e not düş.
- OVR ve efektif nitelik için tablo tabanlı testler.
- Testte elle kurulan 2 kulüplü World SaveCodec ile kaydedilip geri yükleniyor.
- game_core içinde Flutter ve dart:io importu yok. dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P03 — Veri paketi ve dünya üretici

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §7).
GÖREV P03 — Veri paketi ve dünya üretici. Önkoşul: P02.

YAPILACAKLAR
1. Veri paketi şeması (app/assets/data/default_tr/): countries.json, competitions.json (lig kademeleri, kupa, terfi ve düşme kuralları), clubs.json (kimlik, isim, kısa isim, 2 renk, itibar 1-100, stadyum kapasitesi, başlangıç bütçesi), name_pools.json (uyruk bazında ad ve soyad havuzları), overrides/names.json (kulüp kimliği -> isim ve kısa isim; oyuncu yuvası -> isim).
2. Varsayılan paket tamamen kurgusal: 1 ülke, 2 lig kademesi x 18 kulüp, 1 kupa. Kulüp isimlerini kurgusal yer adlarından üret. Gerçek kulüp, oyuncu, marka ismi kullanma.
3. Paket yükleyici ve doğrulayıcı: eksik kimlik, yinelenen isim, bozuk renk, kural tutarsızlığı için okunur hata listesi döner.
4. WorldGenerator(seed, pack): her kulübe itibarına göre 24-26 oyuncu üretir. Pozisyon dağılımı: 3 kaleci, 8 savunma, 8 orta saha, 5-6 hücum. Yaş, nitelik, potansiyel, kişilik, sözleşme, değer ve maaş üretir. Aynı kulüpte aynı tam isim olmaz. Üretim bittikten sonra overrides/names.json uygulanır.
5. tools/bin/data_gen.dart: paketi doğrular, dünyayı üretir, özet basar (kulüp ve lig bazında ortalama OVR, kadro sayıları, maaş toplamları, yaş dağılımı).

KAPSAM DIŞI: arayüz, simülasyon, gerçek isim listesi (kullanıcı PX6 ile verecek).

KABUL KRİTERLERİ
- Doğrulayıcı varsayılan pakette hatasız; bozuk örnek paketlerde doğru hatayı veriyor (test var).
- Aynı tohum -> birebir aynı World (JSON karması eşit). Farklı tohum -> farklı dünya.
- 1. kademe ortalama OVR'si 2. kademeden yüksek; her kulüpte geçerli bir ilk 11 kurulabiliyor.
- overrides uygulanınca isimler değişiyor, kimlikler ve nitelikler değişmiyor (test var).
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Faz 2 — Maç motoru

## P04 — Fizik çekirdeği

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §3.4, §3.5, §6.9).
GÖREV P04 — match_engine fizik çekirdeği. Önkoşul: P03.

YAPILACAKLAR (packages/match_engine, saf Dart)
1. Vec2 ve Disc (konum, hız, yarıçap, ters kütle, sönüm, sekme katsayısı).
2. Pitch: 105 x 68 birim, merkez (0,0). Taç ve kale çizgileri, kale ağzı, direkler (statik disk), ceza alanları, orta daire geometrisi.
3. Sabit adımlı dünya (dt = 1/60 sn): yarı örtük Euler, tick başı sönüm, disk-disk darbe çözümü, disk-direk çarpışması.
4. Top olayları: gol (top merkezi direkler arasında kale çizgisini geçti), taç çizgisinden ve kale çizgisinden çıkış. Tespit, önceki ve sonraki konum arasındaki doğru parçasıyla yapılır (hızlı topta kaçırma olmaz).
5. applyKick(ball, direction, speed) ve oyuncu için hedef hıza yönelme (azami ivme ve azami süratle).
6. EngineConfig: tüm sabitler burada. Başlangıç değerleri: tickRate 60; oyuncu yarıçapı 1.1; top yarıçapı 0.7; direk yarıçapı 0.3; kale genişliği 8.0; oyuncu sönümü 0.96; top sönümü 0.99; top-oyuncu sekme 0.5; oyuncu azami sürati hız niteliğine göre 6.5-9.5 birim/sn; pas sürati 14-30; şut sürati en çok 38.
7. engineVersion sabiti (1'den başlar).
8. Durum karması: tüm disklerin konum ve hızından deterministik özet üreten fonksiyon (testler ve hata ayıklama için).

KAPSAM DIŞI: oyuncu YZ, kurallar, Flutter.

KABUL KRİTERLERİ
- Determinizm: betikli bir senaryoda 2.000 tick sonunda durum karması testte kayıtlı değerle aynı.
- Top duruyor (enerji sönüyor), hiçbir değerde NaN oluşmuyor, azami şut süratinde gol ve çıkış tespiti kaçmıyor (testler var).
- İki disk çarpışınca iç içe kalmıyor; momentum makul korunuyor (test var).
- Ölçüm: 23 diskli 16.200 tick'lik boş simülasyonun süresini raporla (hedef: dart run ile 50 ms altı).
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P05 — Kurallar ve duran toplar

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P05 — Maç kuralları ve duran toplar. Önkoşul: P04.

YAPILACAKLAR (packages/match_engine)
1. Girdi tipleri: MatchSetup (ev, deplasman, tohum, config), TeamSheet (11 + 9 EnginePlayer, diziliş, taktik ayarları, sorumlular), EnginePlayer (kimlik, forma numarası, pozisyon, nitelikler, kondisyon, moral).
2. Maç durum makinesi: PreKickoff, InPlay, GoalPause, ThrowIn, GoalKick, Corner, FreeKick, Penalty, HalfTime, FullTime.
3. Saat: devre başına 135 sn oyun süresi, yalnızca InPlay'de sayar; 0-90 dakikaya eşlenir. Devre arasında sahalar değişir.
4. Yeniden başlatma: kullanan oyuncu seçilir (sorumlu veya en yakın uygun oyuncu), diğerleri duran top konumlarına hızlandırılmış hareketle geçer, kısa gecikmeden sonra top oyuna girer. Taç ayakla kullanılır. Bir duran top 5 sn içinde çözülmezse zorla başlatılır ve sayaç artırılır.
5. Müdahale çözümü: resolveTackle(tackler, carrier) -> temiz kazanım, ıska veya faul. Faul -> serbest vuruş; ceza alanında -> penaltı. Kartlar: sarı, ikinci sarıdan kırmızı, doğrudan kırmızı. Atılan oyuncu sahadan çıkar.
6. Oyuncu değişikliği: takım başına 5 hak, ilk duran topta uygulanır. Sakatlık olayı: oyuncu değiştirilmezse takım eksik oynar.
7. Ofsayt: tespit fonksiyonu ve offsideEnabled bayrağı (şimdilik kapalı).
8. Komutlar (sealed): Substitution, ChangeTactic, QuickShout, ApplyMoraleDelta.
9. Olaylar (sealed): KickOff, Goal (atan, asist, dakika, kendi kalesine), ShotOnTarget, ShotOffTarget, Save, Foul, YellowCard, RedCard, Corner, Offside, Injury, SubstitutionMade, PenaltyAwarded, PenaltyMissed, HalfTime, FullTime.
10. MatchStats: topa sahip olma (kontrol tick'leri), şut, isabetli şut, pas (deneme ve başarılı), top kazanma, faul, korner, ofsayt, kart; oyuncu bazında sayaçlar.
11. Motor arayüzü: MatchEngine(setup); step(); state; drainEvents(); applyCommand(); isFinished; result.

KAPSAM DIŞI: gerçek oyuncu YZ (testlerde betikli sahte beyin kullan).

KABUL KRİTERLERİ (hepsi testli)
- Top dışarı çıkınca doğru türde, doğru takımla, doğru noktadan başlıyor.
- Golden sonra golü yiyen takım başlıyor; skor ve olay doğru.
- İki sarı = kırmızı; atılan oyuncu sahada yok.
- Değişiklik duran topta uygulanıyor; 6. değişiklik reddediliyor.
- Devre arasında sahalar değişiyor; 2 x 135 sn oyun süresi sonunda maç bitiyor.
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P05A — Ortam onarımı ve kabul kapanışı

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §11 ve §13.1).
GÖREV P05A — Ortam onarımı ve P00–P05 kabul kapanışı. Önkoşul: P05.
Bu adım tam erişimli ortam ister: ağ (pub.dev), yerel soketler, SDK önbelleğine ve proje içinde .git dizinine yazma. İlk iş olarak bunları sına. Biri bile yoksa hiçbir şeyi değiştirmeden BLOCKED yaz ve kullanıcıya ajanı tam erişimle başlatmasını söyle.

YAPILACAKLAR
1. Erişim sınaması: dart pub get (ağ), kısa bir flutter test (soket), git init denemesi. Sonuçları raporla.
2. Git: depo yoksa kur. Mevcut durumu "chore: baseline before environment repair" olarak tek commit yap. Bundan sonra her mantıksal adım ayrı commit.
3. Flutter'ı güncel kararlı sürüme yükselt (hedef en az 3.50). Yükseltme yapılamıyorsa mevcut sürümle devam et ve nedenini INSTRUCTIONS §11'e yaz.
4. Bağımlılıklar: tüm paketleri güncel uyumlu sürümlere çıkar. flame ve go_router ekle. Riverpod'u güncel ana sürüme taşı (Notifier / AsyncNotifier). Model eşitliğinde collection kalır; equatable'a geçilmez (K25).
5. Kabuğu go_router'a taşı (kabuk rotası + sekmeler). Davranış ve testler aynı kalır.
6. Yükseltmenin getirdiği uyarıları ve kullanımdan kalkan API'leri temizle (dart fix --apply önerileri dahil).
7. Kalite kapısını standart yoldan çalıştır: dart run tool/check.dart. RNG testini Chrome'da da çalıştır (dart test -p chrome).
8. Mobil doğrulama: iOS simülatöründe ve Android emülatöründe debug derlemesi; uygulama açılıyor, dil TR ve EN arasında değişiyor. Web release derlemesi.
9. P00–P05 kabul kriterlerini PROMPTS.md'den tek tek kontrol et. Sağlananları INSTRUCTIONS §9'da işaretle; sağlanmayanı düzelt veya §11'e yaz.
10. INSTRUCTIONS §2 tablosunu gerçek sürümlerle, §11'i kapanan maddelerle, §13.1 durum sütununu güncelle.

KAPSAM DIŞI: yeni özellik, tema değişikliği (P08A), oyuncu YZ.

KABUL KRİTERLERİ
- dart run tool/check.dart standart yoldan yeşil.
- Git deposu var, çalışma ağacı temiz, bu adımın commit'leri atılmış.
- iOS ve Android debug derlemeleri açılıyor veya eksik araç BLOCKED olarak yazılı.
- INSTRUCTIONS §9'da P00–P05 işaretli ya da açık kalan madde gerekçesiyle §11'de.
- §2 tablosunda "Kurulum bekliyor" ve "geçiş §11" notu kalmadı.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P06 — Oyuncu YZ 1: temel futbol

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.9).
GÖREV P06 — Oyuncu yapay zekâsı 1: temel futbol. Önkoşul: P05.
Bu adımda tüm oyuncuların nitelikleri 50, taktik ayarları ortadadır. Amaç izlenebilir, mantıklı futbol.

YAPILACAKLAR (packages/match_engine)
1. Diziliş şablonları: 8 diziliş için normalize konumlar, iki faz için ayrı (top bizde, top rakipte).
2. Takım beyni (10 Hz): fazı belirler; bloğu topa doğru kaydırır ve sıkıştırır; topa en yakın 1-2 oyuncuyu baskıya, serbest topta varış süresi en kısa oyuncuyu topa gönderir; hücumda destek açıları ve ileri koşular atar.
3. Oyuncu beyni: hedefe yönelme ve varış (ivme sınırlı), takım arkadaşından ayrışma. Top sahibi için fayda puanlı seçim:
   - Şut: mesafe, açı, araya giren oyuncular, baskı.
   - Pas: ilerleme kazancı + alıcının boşluğu + pas hattının güvenliği - risk. Pas alıcının koşu yönüne, önüne atılır.
   - Top sürme: öndeki boş alan.
   - Uzaklaştırma: kendi üçte birinde yoğun baskı.
   - En yüksek puan seçilir; seçime küçük gürültü eklenir.
4. Yumuşak sahiplik: kontrol yarıçapı; top oyuncunun baktığı yönde yay bağıyla taşınır; topla sürat 0.85 katına düşer; müdahale veya sert dönüş kontrolü kaybettirir.
5. Savunma: baskı yapan top sahibine veya kesişme noktasına koşar; diğerleri bölge ve pas hattı kapatır; menzile girince müdahale dener (bekleme süreli), sonuç resolveTackle ile.
6. Kaleci: top ile kale merkezi arasındaki yay üzerinde durur; şutta uzanma menzili ve tepki süresine göre kurtarır (tutar veya çeler); topu boş savunmacıya veya uzun oynar.
7. Duran top davranışları: santra, kale vuruşu, korner (ceza alanına sert pas), serbest vuruş (menzildeyse şut, değilse pas), penaltı.
8. tools/bin/sim_match.dart: tek maç oynatır, olay akışını ve istatistikleri metin olarak basar. Tohum ve --trace (her saniye konum dökümü) seçenekleri olsun.

KAPSAM DIŞI: nitelik ve taktik etkileri, ofsayt, yorgunluk (P07).

KABUL KRİTERLERİ (eşit takımlar, sabit tohumlarla 50 maç, testli)
- Çökme, NaN, takılı kalan duran top yok (zorla başlatma sayacı 0).
- Maç başı gol ortalaması 1.0-5.0; topa sahip olma ortalamada %35-65.
- Topun oyunda kalma oranı %60 üzeri.
- Yığılma yok: duran toplar dışında en yakın takım arkadaşı mesafesi ortalaması 4 birimin üzerinde.
- Her maçta her iki takım en az 1 şut çekiyor; kaleciler ceza alanından çıkıp kaybolmuyor.
- sim_match çıktısını oku ve gözle gördüğün tuhaflıkları (ör. herkes topa koşuyor, kimse pas vermiyor) düzelt; kalanları INSTRUCTIONS §11'e yaz.
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P07 — Oyuncu YZ 2: nitelikler, taktikler, çarpanlar

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.3, §6.4, §6.9, §6.10).
GÖREV P07 — Nitelikler, taktik ayarları ve durum çarpanları. Önkoşul: P06.

YAPILACAKLAR (packages/match_engine)
1. Nitelik etkileri (INSTRUCTIONS §6.9 eşlemesi): hız -> azami sürat ve ivme; dayanıklılık -> yorulma hızı; güç -> ikili mücadele ve itme; pas ve şut -> yön ve güç hatası; top sürme -> topla dönüşte ve müdahalede kontrol kaybı; top kapma -> müdahale başarısı ve faul olasılığı; pozisyon alma -> hedef konuma sadakat ve araya girme öngörüsü; soğukkanlılık -> baskı altında hata ve seçim gürültüsü; kaleci nitelikleri -> uzanma menzili, tepki süresi, tutma veya çelme.
2. Çarpan modeli: TeamSheet ham değerleri taşır (pozisyon uyumu, kondisyon, moral, taktik uyumu, taraftar desteği, ev sahibi). Motor bunları EngineConfig'teki aralıklarla çarpana çevirir (INSTRUCTIONS §6.10 tablosu). Tek bir fonksiyon, tek bir yer.
3. Maç içi yorgunluk: kat edilen mesafe, sprint ve pres seviyesiyle kondisyon düşer; dayanıklılık düşüşü yavaşlatır.
4. Altı taktik ayarının davranışa etkisi:
   - Anlayış: blok yüksekliği, ileri koşan oyuncu sayısı, şut eşiği.
   - Pres: baskıya çıkan oyuncu sayısı ve baskı tetikleme mesafesi; kondisyon maliyeti.
   - Tempo: karar hızı ve pas sürati; hata payı.
   - Genişlik: şeklin yatay yayılımı.
   - Pas tarzı: kısa veya uzun pas seçeneklerinin fayda ağırlığı.
   - Savunma hattı: son hattın yüksekliği.
5. Dört hızlı talimat: 60 sn'lik geçici ayar kaydırmaları.
6. Ofsayt açılır: hücumcular hat farkındalığıyla konum alır; ihlalde endirekt serbest vuruş.
7. ApplyMoraleDelta komutu devre arasında uygulanabilir (P14 kullanacak).
8. Oyuncu puanı (1-10): oyuncu bazlı sayaçlardan hesaplanır.

KAPSAM DIŞI: sayıların ince ayarı (P08).

KABUL KRİTERLERİ (yön testleri; her biri sabit tohumlarla 200 maç)
- OVR'si 10 yüksek takım belirgin biçimde daha çok kazanıyor.
- Yüksek pres: rakip yarı sahada daha çok top kazanma, maç sonunda daha düşük kondisyon.
- Uzun pas: ortalama pas mesafesi artıyor, isabet düşüyor.
- Önde hat ile geride hat: ortalama son hat konumu belirgin farklı.
- Moral 85 olan takım moral 35 olana karşı daha çok puan topluyor; kondisyon %70 kadro %100 kadroya karşı daha az.
- Pozisyon dışı oynatılan kadro daha kötü sonuç alıyor.
- engineVersion artırıldı. dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P08 — Kalibrasyon, benchmark, replay

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.10).
GÖREV P08 — Kalibrasyon, benchmark aracı ve replay. Önkoşul: P07.

YAPILACAKLAR
1. tools/bin/sim_bench.dart: N maç oynatır (isolate ile paralel), tablo ve JSON çıktı verir. Senaryolar: equal, ovr_gap (5, 10, 20), home_advantage, tactic_matrix, morale, condition, familiarity, out_of_position.
2. Taktik matrisi: 6 ön ayar (Dengeli 4-4-2; Kısa pas + yüksek pres 4-3-3; Kontra 4-5-1 geride + uzun pas; Kanat oyunu 4-4-2 geniş; Yoğun baskı 4-2-3-1; Kapalı savunma 5-3-2) eşit kadrolarla birbirine karşı oynar.
3. EngineConfig'i INSTRUCTIONS §6.10'daki kalibrasyon ve karar etkisi hedeflerini tutturacak şekilde ayarla. Bir hedef makul denemelerden sonra tutmuyorsa sessizce değiştirme: ölçümle birlikte yeni hedef öner, INSTRUCTIONS §10'a karar olarak yaz, kullanıcıya bildir.
4. Baskın strateji testi: hiçbir ön ayar diğerlerine karşı ortalamada %58'den fazla kazanmamalı; en az 3 belirgin karşı-taktik ilişkisi (6 puan ve üzeri fark) olmalı.
5. Regresyon testi (slow etiketi, N=300, geniş tolerans): tool/check.dart --full ile çalışır.
6. Performans: tam maçın görüntüsüz süresini ölç; tick döngüsündeki bellek ayırmalarını azaltarak INSTRUCTIONS §6.9 bütçesine indir.
7. Replay: MatchReplay = başlık (takımlar, oyuncular, tohum, engineVersion) + 10 Hz anahtar kareler (22 oyuncu + top, int16'ya nicemlenmiş konum, top sahibi) + olaylar. İkili kodlayıcı + gzip. Hedef boyut maç başına 250 KB altı.
8. MatchFrameSource arayüzü: LiveEngineSource (motoru adımlar, komut kabul eder) ve ReplaySource (kareler arası doğrusal ara değerleme). İkisi aynı kare tipini verir.
9. docs/calibration.md: tüm senaryoların sonuç tablosu. INSTRUCTIONS §6.10 tablolarındaki "Ölçülen" sütunlarını doldur.

KAPSAM DIŞI: arayüz.

KABUL KRİTERLERİ
- §6.10 hedeflerinin tamamı tutuyor veya sapma kararla kayıtlı.
- Baskın strateji testi geçiyor.
- Replay gidiş-dönüş testi: canlı maçın 10 Hz kareleri ile replay kareleri nicemleme toleransı içinde eşit; boyut hedefte.
- Performans bütçesi tutuyor (masaüstü ölçümü raporlandı).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P08A — Görsel dil: sticker tema, ikonlar, avatarlar

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.11 ve §13.3).
GÖREV P08A — Görsel dil: sticker tema, ikon seti, avatar havuzu. Önkoşul: P05A. P09'dan önce yapılır.
Girdi dosyaları: docs/design/DESIGN.md, docs/design/ altındaki mockup'lar, ikon sayfaları (generated_images/ikonlar.png ve ikonlar-2.png veya docs/design/ altındaki kopyaları), docs/design/avatars/ altındaki kafa sayfaları. DESIGN.md veya ikon sayfaları yoksa BLOCKED. Kafa sayfalarından en az 4'ü yoksa avatar kısmını atla ve INSTRUCTIONS §11'e yaz.

YAPILACAKLAR
1. Tema: DESIGN.md'deki renk, yazı, boşluk, köşe, kontur ve gölge değerlerini tema belirteçlerine işle. P01'deki eski değerleri değiştir; ekran kodlarında sabit değer kalmasın. Yazı ailesi Türkçe karakterleri tam desteklemeli; yazı dosyaları uygulamaya gömülür (çalışma anında indirme yok).
2. Ortak bileşenleri sticker tarzına çevir veya ekle: StickerCard (kalın kontur + sert gölge), StickerHeader (eğik şerit başlık), ChunkyButton (birincil ve ikincil), StatTile, Chip, SegmentedSetting, DecisionCard, PlayerRow, ClubBadge (kalkan biçimi, 2 renk + baş harf). Her birinin basılı, seçili ve pasif durumu olsun.
3. Mockup'la karşılaştırma: Ana Sayfa'yı sahte veriyle yeni bileşenlerle kur; docs/design/ içindeki ana sayfa mockup'ıyla yan yana bak ve farkları kapat. Stadyum görseli yoksa yerine düz renkli alan bırak.
4. tools/bin/slice_sheet.dart: bir sayfa görselinin macenta (#FF00FF, toleranslı) zeminini şeffaf yapıp parçalara ayırır. Sabit ızgara varsaymaz: bağlantılı bileşenleri bulur, her parçayı kendi sınırından kırpar, kenarda macenta saçak bırakmaz, kare tuvale ortalar. Çıktı adları bir eşleme dosyasından gelir. Görsel işleme için saf Dart bir paket tools paketine eklenebilir (gerekçesiyle INSTRUCTIONS §2'ye).
5. İkonlar: iki sayfadaki 40 ikonu kes, app/assets/icons/ altına İngilizce adlarla yaz (football, trophy, coins, calendar...). AppIcon bileşeni ve tipli ikon listesi ekle. Sette olmayan ikon gerekirse geçici olarak hazır ikon kullan ve eksik listesini §11'e yaz.
6. Avatarlar: kafa sayfalarını kes, app/assets/avatars/players/ altına sıra numarasıyla yaz. game_core: Player'a avatarId ekle; dünya üretici tohumla atar, aynı kulüpte tekrar etmez; saveVersion artar ve geçiş fonksiyonu eski kayıtlara avatarId atar. Avatar bileşeni: yuvarlak çerçeve, kulüp renginde halka. Görsel yoksa baş harfli yer tutucu gösterir.
7. Geliştirme galerisini (/dev/gallery) yeni bileşenler, tüm ikonlar ve tüm avatarlarla güncelle.
8. Uygulama boyutuna etkisini ölç ve günlüğe yaz.

KAPSAM DIŞI: yeni ekran, oyun mantığı, maç görünümü (maçta oyuncular disk kalır).

KABUL KRİTERLERİ
- Widget testleri 360x640 ve 1280x800'de, yazı ölçeği 1.0 ve 1.3'te taşmasız geçiyor.
- Ana Sayfa mockup'taki düzen ve renklerle uyumlu (ekran görüntüsünü docs/design/ altına kaydet, kalan farkları günlüğe yaz).
- Kesilen her ikon ve avatarın köşe pikselleri şeffaf; hiçbirinde macenta piksel kalmamış (otomatik test).
- Aynı tohum aynı avatar atamasını veriyor; bir kulüpte aynı avatar iki oyuncuda yok (test).
- Eski sürüm kayıt yükleniyor (geçiş testi).
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P09 — Maç ekranı

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P09 — Maç ekranı (Flame). Önkoşul: P08 ve P08A. Arayüzü P08A bileşenleriyle kur.

YAPILACAKLAR (app/lib/match_view ve features/match)
1. MatchScreen bir MatchFrameSource alır (canlı veya replay); ikisini ayırt etmez.
2. Çizim: saha çizgileri; takım renginde diskler (kaleci ayrı renk); yakınlaştırma yeterliyse forma numarası; top; top sahibinde ince halka; golde kısa parlama. Dikey ekranda saha dik, yatay veya geniş ekranda yatay çizilir. Simülasyon sabit adımda ilerler, çizim kareler arasında ara değerleme yapar (60 fps).
3. Hız: 1x, 2x, 4x ve "Sonuca git" (kalan maç görüntüsüz tamamlanır; arayüz donmaz).
4. Üst bilgi: kısa isimler, skor, dakika. Altında son olaylar şeridi (gol, kart, değişiklik).
5. Duraklat paneli (alttan açılır): oyuncu değişikliği (yedek ile sahadaki oyuncuya dokunarak; kondisyon ve puan görünür), 6 taktik ayarı, 4 hızlı talimat.
6. Sekmeler: Saha / İstatistik / Oyuncular (puan ve kondisyon).
7. Devre arası: kısa özet + takım konuşması için DecisionCard yuvası (etkisi şimdilik nötr; P14 dolduracak).
8. Maç sonu ekranı: skor, gol atanlar, istatistik, oyuncu puanları ve "Kararlarının etkisi" bloğu. Blok bir DecisionImpactReport arayüzünden beslenir; bu adımda yalnızca istatistikten çıkan 2-3 gerçek cümle üret (ör. pres seviyesi ve kazanılan top sayısı, son 15 dakikadaki ortalama kondisyon).
9. Giriş: /dev menüsünde "Hızlı maç": varsayılan paketten üretilen iki kulüp karşılaşır.
10. Kritik an kartı (INSTRUCTIONS §6.4): maç başına en çok 2 kez. Tetikleyiciler: 60. dakikadan sonra beraberlik veya tek farkla geride olmak; iki taraftan birinin kırmızı kart görmesi; kendi takımında 3 veya daha fazla oyuncunun kondisyonunun 60'ın altına düşmesi; 10 dakika içinde 2 gol yemek. Maç durur; kart durumu tek cümleyle söyler ve mevcut komutlara karşılık gelen 3 seçenek sunar (ayar değişimi, hızlı talimat, oyuncu değişikliği önerisi) + "Dokunma". Yardımcı açıkken ve "Sonuca git" sırasında kart çıkmaz; ayarlardan kapatılabilir. Tetikleme kuralları game_core'da, sabitleri BalanceConfig'te.

KAPSAM DIŞI: kariyer akışı, ses.

KABUL KRİTERLERİ
- Hızlı maç telefonda baştan sona izlenebiliyor; duraklatıp değişiklik ve ayar değişimi yapılabiliyor ve etkisi sahada görülüyor.
- Widget testi: replay kaynağıyla 5 sn boyunca ekran hatasız çalışıyor; canlı kaynakta "Sonuca git" maçı bitiriyor.
- Kritik an kartı bir maçta en çok 2 kez çıkıyor; seçilen seçenek motor komutu olarak uygulanıyor; yardımcı açıkken ve "Sonuca git"te çıkmıyor (test).
- 360x640 dikey ve 1280x800 yatayda taşma yok.
- Profil modunda orta seviye cihazda 60 fps (ölçümü günlüğe yaz; ölçemiyorsan INSTRUCTIONS §11'e not düş).
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Faz 3 — Kariyer

## P10 — Takvim, lig, hızlı simülasyon

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §3.7).
GÖREV P10 — Takvim, lig ve hızlı simülasyon. Önkoşul: P09.

YAPILACAKLAR (packages/game_core)
1. Sezon takvimi: ağustos-mayıs, haftalık lig maç günü. Gün gün ilerleyen saat ve o günün olay listesi.
2. Fikstür üretici (çember yöntemi, iç saha ve deplasman dengeli) ve puan tablosu (puan, averaj, atılan gol sırasıyla).
3. MatchSimulator arayüzü:
   - FullEngineSimulator: game_core modellerini TeamSheet'e çevirir, match_engine'i çalıştırır.
   - QuickSimulator: ilk 11'lerin efektif niteliklerinden hücum, orta saha, savunma ve kaleci güçleri + taktik etkisi + ev sahibi avantajıyla beklenen gol hesaplar; golleri Poisson'dan çeker; gol atanları, asistleri, kartları, sakatlıkları, oyuncu puanlarını ve kondisyon kaybını üretir.
4. tools/bin/tactic_matrix_gen.dart: sim_bench taktik matrisinden QuickSimulator'ın kullanacağı küçük etki tablosunu üretir (veri dosyası olarak saklanır).
5. QuickSimulator'ı tam motora göre ayarla: eşit ve OVR farklı senaryolarda gol ortalaması +/-0.2, galibiyet yüzdesi +/-5 puan içinde.
6. YZ kulüpleri: pozisyona ve kondisyona göre en iyi 11 (kondisyon 70 altındaysa rotasyon), kadro gücüne uygun basit taktik seçimi.
7. World.advanceDay(): günün maçlarını oynatır (kullanıcının maçı için "kullanıcı maçı bekliyor" durumu döner), tabloyu günceller, kondisyonu toparlar, ceza ve sakatlık sayaçlarını düşürür.
8. tools/bin/season_sim.dart: tüm kulüpler YZ iken bir veya çok sezonu görüntüsüz oynatır, tabloyu ve özet istatistikleri basar.
9. Kilometre taşı M2 kısıtı: kullanıcı kariyeri yalnızca 1. kademede oynanır. 2. kademe ve kupa verisi pakette durur ama simüle edilmez; sezon sonunda terfi ve düşme uygulanmaz. Bunu tek bir yapılandırma bayrağıyla yap (P17 açacak).

KAPSAM DIŞI: arayüz, transfer, finans, gelişim.

KABUL KRİTERLERİ
- Fikstür: herkes herkesle 2 kez; iç saha ve deplasman sayıları eşit; aynı gün iki maç yok (test).
- QuickSimulator ile tam motor arasındaki farklar hedef aralıkta (slow test, --full).
- 50 sezonluk simülasyon: şampiyon en az %80 oranında OVR'si en yüksek 5 kulüpten çıkıyor; 34 maçta şampiyon puanı çoğunlukla 65-90 aralığında.
- Bir sezonun simülasyonu masaüstünde 3 sn altı.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P11 — Yeni kariyer, ana sayfa, kayıt, gelen kutusu

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1, §6.2, §3.6).
GÖREV P11 — Yeni kariyer akışı, ana sayfa, kayıt ve gelen kutusu. Önkoşul: P10.

YAPILACAKLAR
1. Yeni kariyer sihirbazı: menajer adı ve avatarı (menajer avatar havuzu varsa) -> lig ve kulüp seçimi (kartta kulüp gücü, bütçe, yönetim beklentisi) -> dünya tohumla üretilir -> Ana Sayfa.
2. Ana Sayfa: sıradaki maç kartı (rakip, tarih, saha, son 5 maç formu, tek satır rakip özeti); tablo özeti; kadro durumu (ortalama kondisyon ve moral, sakat ve cezalı sayısı); bekleyen karar kartı sayısı; büyük "Devam" düğmesi. Düğmenin etiketi bir sonraki durağı söyler ("Maç gününe git", "Kararı yanıtla").
3. Devam akışı şuralarda durur: kullanıcının maç günü, yanıt bekleyen engelleyici karar kartı, sezon olayı.
4. Gelen kutusu (game_core + arayüz): mesajlar (kategori, tarih, okunma durumu) ve karar kartları. DecisionCard modeli: tür, başlık, metin, 3 seçenek, etki ipuçları, son gün, süre dolunca varsayılan ("yardımcı yanıtladı"). Kartların çoğu engelleyici değildir.
5. Kayıt: SaveStore arayüzü; dosya tabanlı uygulama (path_provider) ve testler için bellek içi uygulama. 3 yuva + otomatik kayıt (her gün ilerlemesinden ve her maçtan sonra, uygulama arka plana geçerken). Kayıt üst verisi (kulüp, tarih, sezon). Bozuk kayıt düzgün hata ekranı verir, çökme yok.
6. Maç günü akışı: Ana Sayfa -> maç öncesi kontrol (geçersiz kadro uyarısı) -> MatchScreen (canlı motor) -> maç sonu -> dünya güncellenir, diğer maçlar hızlı simüle edilir -> Ana Sayfa.
7. Ayarlar: dil, varsayılan maç hızı.

KAPSAM DIŞI: kadro ve taktik düzenleme ekranları (P12; bu adımda YZ'nin en iyi 11'i kullanılır), transfer, finans.

KABUL KRİTERLERİ
- Yeni kariyer -> 3 maç günü oynanıyor (biri canlı izlenerek, ikisi "Sonuca git" ile), tablo doğru güncelleniyor.
- Uygulama kapatılıp açılınca otomatik kayıttan aynı noktadan devam ediyor (entegrasyon testi).
- Kayıt gidiş-dönüş testi: yüklenen World, kaydedilenle eşit.
- Ana Sayfa'dan bir sonraki maça en çok 3 dokunuşla gidiliyor (test).
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P12 — Kadro ve taktik ekranları

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1, §6.3, §6.4).
GÖREV P12 — Kadro ve taktik ekranları. Önkoşul: P11.

YAPILACAKLAR
1. Kadro listesi: sıralama (pozisyon, OVR, yaş, kondisyon, moral, değer), hat filtresi, durum ikonları (sakat, cezalı, mutsuz, rol vaadi).
2. Oyuncu ayrıntısı: nitelik çubukları ve son aydaki değişim oku, pozisyonlar, kişilik, sözleşme ve rol vaadi, form, sezon istatistikleri.
3. Taktik ekranı:
   - Dizilişli saha: yuvaya ve oyuncuya dokunarak veya sürükleyerek yer değiştirme; 9 yedek.
   - Pozisyon dışı uyarısı, ceza yüzdesiyle birlikte.
   - "En iyi 11": pozisyon, kondisyon ve cezaları dikkate alır; kimseyi yanlış hatta koymaz.
   - 8 diziliş seçici; 6 ayar SegmentedSetting ile, her birinin altında tek satır takas açıklaması (INSTRUCTIONS §6.4 tablosu).
   - Kaptan ve duran top sorumluları.
   - 3 adlandırılabilir ön ayar: kaydet ve yükle.
   - Taktik uyumu göstergesi; değişiklik uyumu düşürecekse uygulamadan önce "Bu değişiklik uyumu yaklaşık %X düşürür" uyarısı.
4. Rakip raporu kartı: beklenen diziliş ve tarz + taktik matrisinden türetilen tek satır öneri (ör. "Rakip önde savunuyor: uzun pas ve hızlı forvet işe yarayabilir").
5. Doğrulama: 11 oyuncu, 1 kaleci, sakat ve cezalı yok. Geçersiz kadroyla maça çıkılamaz; "Yardımcı düzeltsin" seçeneği var.
6. Taktik uyumu mantığı (game_core): maç ve idmanla artış, diziliş veya ayar değişiminde düşüş; sabitler BalanceConfig'te.
7. DecisionImpactReport'u gerçek kıl: maç sonunda ayarlarla istatistikleri karşılaştıran 3-4 cümle (pres ve top kazanma, pas tarzı ve isabet, hat yüksekliği ve yakalanan ofsayt veya arkaya yenen top, uyum cezası, pozisyon dışı oyuncunun puanı).
8. Oyuncunun göründüğü her yerde (liste, ayrıntı, saha yuvası) P08A avatar bileşenini kullan.

KAPSAM DIŞI: idman, transfer işlemleri (düğmeler yer tutucu kalabilir).

KABUL KRİTERLERİ
- "En iyi 11" her varsayılan kulüpte geçerli ve pozisyon uyumlu kadro kuruyor (test).
- Doğrulama kuralları ve uyum artış ve düşüş mantığı testli.
- Ön ayar kaydet ve yükle, kayıt dosyasında kalıcı.
- Yer değiştirme widget testi; 360x640'ta saha ve yedekler taşmadan kullanılabiliyor.
- dart run tool/check.dart yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P13 — İdman, gelişim, sakatlık

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1, §6.5).
GÖREV P13 — İdman, oyuncu gelişimi, kondisyon ve sakatlık. Önkoşul: P12.

YAPILACAKLAR
1. İdman ekranı: tek kart. Odak (5 seçenek) + yoğunluk (3 seçenek), her seçeneğin altında tek satır etki açıklaması. En çok 3 bireysel program. "Yardımcıya bırak" anahtarı (fikstüre göre seçer: yoğun fikstürde dinlenme, boş haftada gelişim).
2. Gelişim modeli (haftalık): yaş eğrisi, potansiyele uzaklık, odak uyumu, yoğunluk, oynanan dakika, antrenman tesisi seviyesi, Profesyonel kişilik bonusu ve küçük rastgelelik. 30 yaş üstünde fiziksel gerileme.
3. Aylık "Gelişim raporu" mesajı: en çok gelişen 3 ve gerileyen 3 oyuncu.
4. Kondisyon: günlük toparlanma, maç yükü, yoğunluk etkisi, dinlenme haftası.
5. Sakatlık: kaynaklar (maç olayı, idman yoğunluğu, yatkınlık, düşük kondisyonla oynama); süre sınıfları (hafif 3-10 gün, orta 2-6 hafta, ağır 2-6 ay); sağlık tesisi süreyi kısaltır; dönen oyuncu düşük kondisyonla başlar.
6. Taktik odağı taktik uyumunu artırır.
7. season_sim'i genişlet: idman politikası senaryoları (hep yoğun, hep hafif, yardımcı) için gelişim, sakatlık ve ortalama kondisyon tablosu.

KAPSAM DIŞI: moral (P14), altyapı (P17).

KABUL KRİTERLERİ (season_sim ile, slow test)
- Kulüp başına sezonluk sakatlık ortalaması 8-18.
- Düzenli oynayan 18 yaşındaki yüksek potansiyelli oyuncu sezonda +4 ile +8 OVR kazanıyor; 33 yaşındaki 1-3 kaybediyor.
- "Hep yoğun": gelişim daha yüksek ama sakatlık en az %40 fazla ve ortalama kondisyon düşük. "Hep hafif": tersi. Hiçbir politika her ölçütte üstün değil (tablo docs/balance-report.md'ye).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P14 — Moral, röportajlar, takım konuşmaları

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1, §6.7, §6.10).
GÖREV P14 — Moral sistemi, röportajlar ve takım konuşmaları. Önkoşul: P13.
Hedef: basın ve konuşma seçimleri sonuçları gerçekten etkilesin, ama tek başına maç kazandırmasın ve oyuncuyu yormasın.

YAPILACAKLAR
1. Moral modeli (game_core): oyuncu bazında 0-100, zamanla 60'a doğru kayar. Girdiler ve ağırlıkları BalanceConfig'te: maç sonucu ve beklentiye göre fark, forma süresi ile rol vaadi uyumu, sözleşme durumu, basın ve konuşma etkileri, kaptanın Lider kişiliği. Takım morali: oynama süresiyle ağırlıklı ortalama.
2. Kişilik tepki matrisi: 5 kişilik x 3 ton (övgü, iddia, eleştiri) için çarpanlar.
3. Röportaj sistemi:
   - Tetikleyiciler: önemli maç öncesi (derbi, zirve, düşme hattı, kupa), maç sonu, 3 ve üzeri maçlık seri, transfer söylentisi, mutsuz oyuncu, yönetim baskısı.
   - Haftada en çok 2 kart. Her kartta "Yardımcı konuşsun" (nötr etki).
   - Soru bankası: app/assets/content/press_tr.json ve press_en.json; 8 bağlamda toplam en az 40 soru, her soruda 3 cevap (Sakin, İddialı, Sert). Her cevap etki şablonu taşır: takım morali, hedef oyuncu morali, yönetim güveni, taraftar desteği, baskı, rakip motivasyonu.
   - Koşullu etkiler: "iddialı söz" bir sonraki maçın sonucuna bağlanır (başarı -> ödül, başarısızlık -> ceza).
   - Metinlerde gerçek kişi veya marka, küfür, siyaset yok.
4. Menajer imajı: cevapların tonuyla birikir (Mütevazı, Özgüvenli, Sert). İmajla tutarlı cevabın etkisi artar, sık ton değişimi etkiyi azaltır.
5. Takım konuşması: devre arasında her maç, maç öncesinde yalnızca önemli maçlarda. 3 seçenek: Sakinleştir, Motive et, Sert çık. Etki skor durumuna (önde, berabere, geride, farklı geride) ve kişiliklere göre hesaplanır; motora ApplyMoraleDelta ile uygulanır. Atlanırsa etki sıfırdır.
6. Arayüz: DecisionCard'da ton ve etki ipucu ikonları (kesin sayı yok). Sonuç geri bildirimi: ertesi gün kısa mesaj ("Sözlerin soyunma odasında karşılık buldu") ve maç sonu raporunda konuşmanın etkisi satırı.
7. Sınırlar: tek kararın etkisi INSTRUCTIONS §6.10'daki tavanı aşamaz; tavanlar BalanceConfig'te.

KAPSAM DIŞI: finans etkileri (P15 yönetim güveni ve taraftar desteğini kullanacak).

KABUL KRİTERLERİ
- Tek röportaj veya konuşma kararı ilgili maçta galibiyet yüzdesini 1-3 puan oynatıyor (sim_bench senaryosu, slow test).
- Sezonluk politika testi (season_sim, betikli cevaplar): "sürekli isabetli cevap" ile "sürekli kötü cevap" arasında ortalama moral farkı 8-15, sezon puan farkı 2-6. "Hep yardımcı" politikası nötre yakın (+/-1 puan).
- Haftalık kart tavanı ve kişilik çarpanları testli.
- Soru bankası doğrulayıcısı: her soruda 3 cevap, her cevapta etki, TR ve EN eşleşiyor.
- INSTRUCTIONS §6.10 "Ölçülen" sütunu güncellendi. dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P14A — Sade sezon sonu ve sezon özeti

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.12 ve §13.4).
GÖREV P14A — Sade sezon sonu ve sezon özeti. Önkoşul: P14. Kilometre taşı M2'nin oyun tarafını kapatır.

YAPILACAKLAR
1. Sezon sonu boru hattı (game_core; sıralı, yeniden çalıştırılabilir, her adımı testli): son tablo -> ödüller (gol kralı, sezonun oyuncusu) -> yönetim değerlendirmesi (hedef tuttu mu; güven güncellenir, bu sürümde kovulma yok) -> yaş ilerlemesi ve sezonluk gelişim kapanışı -> kondisyon, ceza ve sakatlıkların yeni sezona taşınma kuralları -> yeni fikstür -> yeni sezon hedefi -> geçmiş arşivi (sezon kaydı, kulüp rekorları).
2. Bu adımda yok: transfer, sözleşme bitişi, emeklilik, genç oyuncu, terfi ve düşme. Boru hattını bu adımların sonradan araya eklenebileceği biçimde kur (P16 ve P17 genişletecek).
3. Sezon özeti ekranı: lig sırası ve hedefle karşılaştırma; galibiyet, beraberlik, mağlubiyet; en golcü ve en yüksek puanlı oyuncu; en uzun seri; en çok gelişen oyuncu; sezonun öne çıkan 3 kararı (DecisionImpactReport kayıtlarından: en çok işe yarayan taktik, en etkili röportaj veya konuşma, en verimli idman odağı).
4. Paylaşım kartı: özetin tek görsel olarak dışa aktarımı (cihazın paylaş menüsü). Kartta yalnızca kurgusal isimler ve oyun adı bulunur. Paylaşım için gereken paket gerekçesiyle eklenir.
5. Geçmiş ekranı: oynanan sezonlar ve kulüp rekorları (sade liste).
6. "Yeni sezona başla" akışı: özet -> yeni hedef kartı -> Ana Sayfa.

KAPSAM DIŞI: finans, transfer, altyapı, tesis, kupa.

KABUL KRİTERLERİ
- Entegrasyon testi: sezonu "Sonuca git" ile bitir, özeti gör, ikinci sezonun ilk maç gününe gel; arada kayıt ve yükleme çalışıyor.
- 10 sezonluk görüntüsüz simülasyon hatasız; kadrolar yaşlansa da her kulüp geçerli 11 kurabiliyor.
- Özetteki sayılar maç kayıtlarıyla tutarlı (test).
- Paylaşım görseli 360 genişlikte ve 1.3 yazı ölçeğinde taşmasız üretiliyor.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P14B — Kapalı test sürümü

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §13.2 ve §13.4).
GÖREV P14B — Kapalı test sürümü (kilometre taşı M2). Önkoşul: P14A.
Amaç: oyunu 5–10 kişiye oynatıp şu soruya yanıt almak: "Kararlarımın sonucu değiştirdiğini hissettim mi, ikinci sezona başlamak istedim mi?"

YAPILACAKLAR
1. Kısa karşılama: en çok 3 adım, atlanabilir (Devam düğmesi, taktik ekranı, maç kontrolleri). Tam onboarding P19'da.
2. Ayarlar > "Geri bildirim": sürüm, cihaz ve kariyer özetini içeren metni panoya kopyalar veya paylaş menüsünü açar. Ağ çağrısı yok.
3. Sürüm ve derleme numarası Ayarlar'da görünür; "Test sürümü" etiketi.
4. "Yakında" ekranı: bu sürümde olmayanlar (transfer, finans, kupa, online) tek listede.
5. Paketler: Android için test imzalı release APK; iOS için TestFlight arşivi. Apple hesabı veya imza yoksa iOS kısmını BLOCKED yaz, Android ile devam et.
6. docs/test-plani.md: test edenlere verilecek 1 sayfalık yönerge (ne oynanacak, ne kadar süre) ve 8 soruluk geri bildirim formu taslağı (karar etkisi hissi, sıkılma noktaları, anlaşılmayan ekranlar, maç izleme hızı tercihi, ikinci sezona başlama isteği).
7. Dayanıklılık: 50 rastgele tohumla tam sezon simülasyonu hatasız. Yeni kariyer -> sezon -> ikinci sezon bir kez elle uçtan uca oynanır ve sonuç günlüğe yazılır.

KAPSAM DIŞI: mağaza yayını, reklam, satın alma, analitik.

KABUL KRİTERLERİ
- Android APK temiz bir cihazda veya emülatörde kuruluyor ve bir sezon oynanabiliyor.
- iOS TestFlight arşivi üretiliyor veya eksik girdi BLOCKED olarak yazılı.
- INSTRUCTIONS §13.4'teki M2 ölçütlerinin her biri işaretlendi veya açık kalanı §11'de.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P15 — Finans, yönetim, taraftar

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1, §6.8).
GÖREV P15 — Finans, yönetim kurulu ve taraftar. Önkoşul: P14B.

YAPILACAKLAR
1. Finans (game_core): haftalık maaş gideri; maç günü geliri (kapasite x doluluk x bilet fiyatı; doluluk taraftar desteği, form ve rakip itibarına bağlı); sezonluk sponsor; yayın ve ödül geliri; transfer ve maaş bütçesi ayrımı.
2. Anlamlı seçimler:
   - Bilet fiyatı 3 kademe: gelir artar, doluluk ve taraftar desteği düşer.
   - Sezon başında 3 sponsor teklifinden biri: sabit yüksek, başarı primli, kısa süreli. Karar kartı olarak gelir.
3. Yönetim: sezon başı lig hedefi (kulüp itibarına göre); yönetim güveni maç sonuçları, hedefe göre konum, finans ve basın etkileriyle güncellenir; uyarı mesajları; güven 20'nin altında 4 hafta kalırsa kovulma -> 2-3 kulüpten iş teklifi veya kariyeri bitirme.
4. Taraftar desteği: sonuçlar, bilet fiyatı, basın ve yıldız transferleriyle değişir; doluluğu ve ev sahibi avantajını etkiler (INSTRUCTIONS §6.10 tavanı).
5. Koruma: maaş bütçesi aşılıyorsa yönetim transferi engeller; borç sınırı.
6. Kulüp sekmesi > Finans ekranı: özet, son 8 haftanın gelir ve gider çubukları, bilet fiyatı ayarı, yönetim güveni ve taraftar desteği göstergeleri, sezon hedefi.
7. Menajer itibarı (0-100): sonuçlar, hedef başarısı ve yönetilen kulübün itibarına göre değişir. Sezon sonunda itibara uygun 0-2 kulüpten iş teklifi karar kartı olarak gelir (kovulmayı beklemeden). Kabul edilirse kariyer yeni kulüpte sürer.
8. Aylık mini hedef: yönetimden ayda en çok 1 karar kartı (ör. "Bu ay 2 genç oyuncuya ilk 11'de şans ver", "Derbiyi kaybetme", "Maaş bütçesini aşma"). Kabul edilir veya geçilir. Başarı yönetim güveni ve küçük bütçe ödülü, kabul edilip başarılamayan hedef küçük güven kaybı getirir. En az 10 hedef şablonu (TR + EN); koşulları oyun verisinden otomatik ölçülür.

KAPSAM DIŞI: transfer işlemleri (P16), tesisler (P18A).

KABUL KRİTERLERİ
- season_sim 10 sezon: YZ kulüplerinin bakiyeleri ne patlıyor ne çöküyor (ortanca değişim bandı raporlanır); her şeyi yardımcıya bırakan kullanıcı iflas etmiyor.
- Bilet fiyatı ve sponsor seçeneklerinin hiçbiri her durumda üstün değil (senaryo tablosu docs/balance-report.md'ye).
- Kovulma ve iş teklifi akışı testli; kabul edilen teklif kariyeri yeni kulübe taşıyor.
- Mini hedeflerin koşul ölçümü ve ödülleri testli; aynı ayda birden fazla hedef gelmiyor.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P16 — Transferler ve sözleşmeler

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1, §6.6).
GÖREV P16 — Transferler ve sözleşmeler. Önkoşul: P15.

YAPILACAKLAR
1. Değer ve maaş formülleri (OVR, yaş, potansiyel, sözleşme süresi, kulüp itibarı); BalanceConfig'te.
2. Transfer dönemleri (yaz, kış). Transfer ekranı: arama ve filtre (pozisyon, yaş, OVR aralığı, azami değer), takip listesi, satılık oyuncular, serbest oyuncular.
3. Gözlemci bu adımda yok (sürüm 1.1, P18A): tüm oyuncuların nitelikleri görünür.
4. Teklif: tek sayı. Kulüp YZ kabul eder, karşı teklif verir veya reddeder (en çok 3 tur). Etkenler: değer, oyuncunun kadrodaki önemi, kalan sözleşme, satılık durumu, kulübün finansı.
5. Sözleşme görüşmesi: tek ekran, 3 kaldıraç (maaş, süre, rol vaadi) ve canlı kabul olasılığı çubuğu. Oyuncunun sabrı 3 tur. Oyuncunun ilgisi: kulüp itibarı, forma şansı.
6. Rol vaadi takibi: vaat edilen süreyi alamayan oyuncunun morali düşer, önce uyarı kartı gelir, sonra ayrılmak ister (P14 moral girdisi).
7. Yenileme: son 12 ayda karar kartı. Yardımcı, kullanıcının belirlediği maaş tavanı içinde yenileyebilir.
8. Gelen teklifler: kullanıcının oyuncularına karar kartı (kabul, pazarlık, ret). Reddedilen büyük teklif oyuncunun moralini etkileyebilir.
9. YZ kulüpleri arası transferler: dönem içinde haftalık; pozisyon ihtiyacı ve bütçeye göre alım, fazlalığı satma; kadrolar 20-28 arasında kalır.
10. Kadro sınırı 18-30.

KAPSAM DIŞI: kiralama, takas, menajer komisyonu (bilerek yok; sade kalacak); gözlemci (P18A).

KABUL KRİTERLERİ
- Hiçbir işlemden sonra bütçe eksiye düşmüyor; değer formülü OVR ve potansiyelde monoton (test).
- season_sim 10 sezon: lig OVR ortalamaları +/-3 içinde sabit; hiçbir kulüp 18 oyuncunun altına düşmüyor.
- Sömürü testi: "al ve hemen sat" betikli politikası sistematik kâr üretmiyor.
- Sözleşme ekranında bir oyuncu en çok 3 turda bağlanıyor veya masa kapanıyor; kabul olasılığı çubuğu gerçek olasılıkla tutarlı (test).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P17 — Altyapı ve tam sezon sonu

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P17 — Altyapı ve tam sezon sonu. Önkoşul: P16.

YAPILACAKLAR
1. Tesisler bu adımda yok (sürüm 1.1, P18A): tesis seviyeleri kulüp itibarından türetilen sabit değerlerdir.
2. Altyapı: sezonda bir kez genç oyuncu grubu gelir (sayı ve kalite altyapı seviyesi ve kulüp itibarına bağlı). Karar kartı: kadroya al veya serbest bırak.
3. P14A'daki sezon sonu boru hattını tam hale getir (sıralı, yeniden çalıştırılabilir, her adımı testli). 2. kademe simülasyonu ile terfi ve düşme bu adımda açılır, P10'daki bayrak kalkar: son tablolar -> ödüller (gol kralı, sezonun oyuncusu) -> para ödülleri -> terfi ve düşme -> yönetim değerlendirmesi -> biten sözleşmeler -> emeklilik (35 yaş üstü olasılıkla) -> yaş ilerlemesi -> genç oyuncular -> oyuncu havuzunu sabit tutacak yeni üretim -> yeni fikstür -> yeni hedef -> sponsor seçimi -> geçmiş arşivi.
4. Geçmiş ekranı: sezonlar, kupalar, kulüp rekorları, menajer kariyer özeti.
5. Kulüp sekmesi > Altyapı ekranı: gelen gençler, kadroya alma ve serbest bırakma.

KAPSAM DIŞI: kupa (P18), tesisler ve gözlemci (P18A).

KABUL KRİTERLERİ
- 20 sezonluk görüntüsüz simülasyon: oyuncu sayısı +/-%5 içinde sabit; yaş dağılımı ve lig OVR ortalamaları sabit; kayıt dosyası boyutu ve yükleme süresi raporlandı.
- Sezon geçişi kullanıcı kariyerinde uçtan uca çalışıyor (entegrasyon testi: sezonu "Sonuca git" ile bitir, yeni sezonun ilk maçına gel).
- Terfi ve düşme iki kademe arasında doğru uygulanıyor; kullanıcı küme düşerse kariyer alt ligde sürüyor (test).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P18 — Kupa

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P18 — Ulusal kupa. Önkoşul: P17. Sürüm 1.1 kapsamındadır; sıra olarak P22'den sonra gelir.

YAPILACAKLAR
1. Tek maçlı eleme kupası: kura, hafta içi maç günleri, tur ödülleri.
2. Beraberlikte doğrudan penaltı atışları. match_engine'e seri penaltı modu ekle: atıcı sırası (penaltıcı önce), şut ve kaleci çözümü niteliklere ve morale bağlı; maç ekranında izlenebilir.
3. Kupa ekranı (eleme ağacı), ana sayfada kupa maçı kartı, yönetimin ikincil hedefi.
4. Fikstür sıkışıklığı: hafta içi maç kondisyonu etkiler; yardımcı rotasyon önerir.
5. QuickSimulator'a penaltı sonucu desteği.

KABUL KRİTERLERİ
- Kupa sezon boyunca doğru ilerliyor; penaltılarla biten maç doğru kaydediliyor (test).
- Sezon sonu boru hattı kupa ödüllerini ve geçmişi işliyor.
- engineVersion artırıldı; dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P18A — Tesisler ve gözlemci

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.6 ve §6.8).
GÖREV P18A — Tesisler ve gözlemci. Önkoşul: P18. Sürüm 1.1.

YAPILACAKLAR
1. Tesisler: Stadyum (kapasite), Antrenman (gelişim hızı), Altyapı (genç kalitesi), Sağlık (sakatlık süresi). Seviye 1-5; maliyet ve oyun günü cinsinden inşa süresi; aynı anda tek inşaat. Mevcut kayıtlarda başlangıç seviyeleri kulüp itibarından türetilir (kayıt geçişi).
2. Kulüp sekmesi > Tesisler ekranı; her yükseltmede tek satır etki açıklaması.
3. YZ kulüpleri de bütçeleri elverdikçe tesis yükseltir (basit kural).
4. Gözlemci: bilgi seviyesi 0-3; düşük seviyede başka kulüplerin oyuncularının nitelikleri aralık olarak görünür. Tek gözlemci bir lige atanır, her hafta bilgi seviyesi yükseltir. Yardımcıya bırakılabilir. Mevcut kayıtlarda kullanıcının kendi ligi tam bilinir sayılır.

KABUL KRİTERLERİ
- Tesis seviyelerinin etkisi season_sim tablosunda görülüyor; hiçbir tesis ilk sezonda kendini amorti etmiyor, hiçbiri 10 sezonda amorti edilemez değil.
- Bilgi seviyesi düşükken görünen aralık gerçek değeri her zaman içeriyor (test).
- Eski kayıtlar yükleniyor (geçiş testi).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P18B — Senaryo modu ve isim editörü

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.12 ve §7).
GÖREV P18B — Senaryo modu ve isim editörü. Önkoşul: P18A. Sürüm 1.1.

YAPILACAKLAR
1. Senaryo modu: hazır başlangıç durumu + hedef + süre. Senaryolar veri dosyasından gelir (app/assets/content/scenarios.json): başlangıç kulübü ve durumu (puan, kalan maç, bütçe, sakatlar), hedef (ör. ligde kal, ilk 4'e gir, kupayı al) ve kısıtlar (ör. transfer yok).
2. En az 6 senaryo: "Son 10 maçta ligde kal", "En düşük bütçeyle ilk yarıda bitir", "Yeni çıkan takımla tutun", "Genç kadroyla ilk 6", "Kupa serüveni", "Kriz: 5 maçtır kazanamayan takımı toparla".
3. Senaryo sonu ekranı: hedef tuttu mu, 1-3 yıldız, en iyi sonuç kaydı. Ana menüde Kariyer ve Senaryolar ayrı girişler.
4. Senaryo kayıtları kariyer kayıtlarından ayrı tutulur.
5. İsim editörü: kulüp ve oyuncu adlarını oyun içinde düzenleme; isim paketini dosya olarak dışa ve içe aktarma (overrides/names.json biçimi). İçe aktarmada doğrulayıcı çalışır. Düzenlemeler yalnızca kullanıcının cihazında kalır; online mod bu isimleri kullanmaz.

KABUL KRİTERLERİ
- Her senaryo baştan sona oynanabiliyor; hedef ölçümü testli.
- Dışa aktarılan isim paketi başka bir kayıtta içe alınınca aynı isimler görünüyor; bozuk dosya anlaşılır hata veriyor (test).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Faz 4 — Cila ve mobil yayın

## P19 — Onboarding, yardımcı, denge turu

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1).
GÖREV P19 — Onboarding, yardımcı ayarları ve denge turu. Önkoşul: P17.

YAPILACAKLAR
1. İlk açılış rehberi: en çok 5 adım, atlanabilir (Ana Sayfa, Kadro, Taktik, Devam, maç kontrolleri). Her ayarın yanında "?" ile tek cümlelik açıklama.
2. Yardımcı ayarları ekranı: sistem bazında aç ve kapat (kadro, idman, sözleşme yenileme, basın, rotasyon).
3. Zorluk: 3 seviye. Yalnızca yönetim sabrını, transfer YZ'sinin pazarlık sertliğini ve başlangıç bütçesini etkiler. Maç motoruna gizli avantaj veya dezavantaj eklenmez.
4. Denge turu: sim_bench ve season_sim çıktılarından docs/balance-report.md üret; aykırı değerleri BalanceConfig'te düzelt; INSTRUCTIONS §6.10 hedefleri korunmalı.
5. Karar yükü denetimi: yardımcı açıkken tipik bir oyun haftasında zorunlu karar sayısını ölç (hedef 3 ve altı); fazlaysa kartları engelleyici olmaktan çıkar veya birleştir.
6. Ses ve dokunsal geri bildirim: düdük, şut, gol tezahüratı; golde titreşim. Yalnızca lisansı açık (CC0 veya üretilmiş) sesler; kaynaklarını docs/assets-licenses.md'ye yaz. Ayarlardan kapatılabilir.
7. Forma rengi çakışması: renkler yakınsa deplasman takımı ikincil rengini kullanır; renk körlüğüne uygun kontrast kontrolü.

KABUL KRİTERLERİ
- Rehber atlanabiliyor ve bir daha çıkmıyor; ayarlardan yeniden başlatılabiliyor.
- Yardımcı tamamen açıkken Ana Sayfa'dan sonraki maça en çok 3 dokunuş (test).
- Zorluk seviyeleri maç motoru sonuçlarını değiştirmiyor (test: aynı tohum, aynı skor).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P20 — Performans, sağlamlık, test

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P20 — Performans, sağlamlık ve test kapsamı. Önkoşul: P19.

YAPILACAKLAR
1. Profil: maç ekranı, "Devam" ve sezon sonu. Ağır hesapları mobilde isolate'e taşı; web için parçalı çalıştırma yolunu hazır tut (arayüz donmaz).
2. Hedefler (orta seviye cihaz): kayıt 400 ms altı, yükleme 1.5 sn altı, gün ilerletme 300 ms altı, maç ekranı 60 fps.
3. Entegrasyon testi: yeni kariyer -> 1 maç "Sonuca git" -> 1 hafta ilerle -> karar kartı yanıtla -> kaydet -> yeniden başlat -> yükle.
4. Dayanıklılık: 200 rastgele tohumla tam sezon simülasyonu, istisna yok.
5. Hata yönetimi: genel hata ekranı ("kaydı dışa aktar" seçeneğiyle), yerel log dosyası. Üçüncü taraf çökme raporlama ekleme; gerekli görürsen öneri olarak yaz ve kullanıcıya sor.
6. Kayıt migration testi: depoda saklanan v1 örnek kaydı her sürümde yüklenebilmeli.
7. Uygulama boyutunu ve bellek tepe değerini raporla.

KABUL KRİTERLERİ
- Hedef süreler ölçüldü ve günlüğe yazıldı; tutmayanlar INSTRUCTIONS §11'de.
- Entegrasyon ve dayanıklılık testleri yeşil.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P21 — Mağaza hazırlığı

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §7).
GÖREV P21 — iOS ve Android yayın hazırlığı. Önkoşul: P20.
Önce kullanıcıya sor ve yanıtı bekle: uygulama adı, paket kimliği, sürüm numarası.

YAPILACAKLAR
1. Uygulama adı, paket kimliği, sürümleme. dev ve prod derleme türleri.
2. Uygulama ikonu ve açılış ekranı: özgün, üretilmiş tasarım. Gerçek kulüp veya marka çağrışımı yok.
3. Android: imza yapılandırması ortam değişkenlerinden okunur (anahtar depoya girmez); AAB derleme komutu.
4. iOS: Swift Package Manager; imza ve arşiv adımları belgelenir.
5. docs/legal/: gizlilik politikası ve kullanım şartları taslakları (TR ve EN). Oyun offline'dır; toplanan veri yoksa bunu açıkça yaz.
6. docs/store/: mağaza metni taslakları (TR ve EN: başlık, kısa ve uzun açıklama, anahtar kelimeler), ekran görüntüsü listesi, yaş derecelendirme yanıtları.
7. docs/release-checklist.md: adım adım yayın listesi. Fikri mülkiyet denetimi: mağaza metninde, ekran görüntülerinde ve varsayılan veri paketinde gerçek kulüp, oyuncu, lig ismi veya logosu yok.
8. Kullanıcının yapması gerekenleri BLOCKED olarak listele: geliştirici hesapları, imza anahtarları, gizlilik politikası adresi.

KABUL KRİTERLERİ
- Android release AAB ve iOS release derlemesi (imzasız arşiv dahil) hatasız üretiliyor veya eksik kullanıcı girdisi BLOCKED olarak yazılı.
- Yayın listesi eksiksiz; fikri mülkiyet denetimi maddeleri işaretli.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P22 — Gelir modeli (isteğe bağlı)

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §4.7 ve K07).
GÖREV P22 — Gelir modeli. Önkoşul: P21. Kod yazmadan önce modeli kullanıcıya onaylat.

ÖNERİLECEK VARSAYILAN MODEL
- Ücretsiz oyun.
- İsteğe bağlı ödüllü reklam: yalnızca kozmetik veya rahatlık ödülü. Maç gücünü etkileyen hiçbir şey reklamla veya parayla alınmaz.
- Tek seferlik satın alma: "Reklamsız + Destekçi paketi" (kozmetik: rozet şablonları, saha teması).
- Sürüm 1.1'den sonra: senaryo paketleri (P18B) ek içerik olarak satılabilir.
- Bekleme zamanlayıcısı, enerji sistemi, sandık yok.

YAPILACAKLAR (onaydan sonra)
1. AdsService ve PurchaseService arayüzleri; gerçek uygulamalar (google_mobile_ads, in_app_purchase) ve testler için sahte uygulamalar.
2. Her harcamada onay penceresi. Satın alımları geri yükleme.
3. Rıza akışları (iOS izleme izni, reklam rızası). Reklam hiçbir zaman maç sırasında veya karar ortasında çıkmaz.
4. Ağ çağrısı yalnızca bu servislerde; oyunun geri kalanı offline çalışmaya devam eder.
5. Mağaza ürün kimlikleri ve reklam birimi kimlikleri için BLOCKED.

KABUL KRİTERLERİ
- Sahte servislerle tüm akışlar testli; reklamsız paket alınınca reklam hiçbir yerde çıkmıyor.
- Satın alma olmadan oyunun tamamı oynanabiliyor; satın alma maç sonuçlarını etkilemiyor (test).
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Faz 5 — Online

## P23 — Online mimari (tasarım)

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle K02, K03, K10).
GÖREV P23 — Online mimari tasarımı. Önkoşul: P21. Bu adımda kod yazma.

docs/online-architecture.md dosyasını yaz:
1. Sunucu teknolojisi önerisi ve gerekçesi (taslak: ASP.NET Core + PostgreSQL + Dapper + Hangfire + SignalR; maç motoru Dart AOT komut satırı aracı olarak çağrılır). Alternatifleri bir paragrafta değerlendir.
2. Online lig kuralları: lig başına kulüp sayısı; her kulüpte en çok 1 insan menajer, kalanlar YZ; günde 1 maç günü, sabit saatte; kadro ve taktik için son teslim saati; sunucu simüle eder, istemci replay izler; sezon uzunluğu; pasif menajerde yardımcı devreye girer.
3. Hesaplar: misafir cihaz hesabı, sonradan Apple veya Google'a bağlama, hesap silme.
4. Veri modeli (tablolar ve ilişkiler) ve API sözleşmesi (REST uçları + SignalR olayları; docs/online-api.yaml olarak OpenAPI).
5. Motor işçisi protokolü: engine_cli girdi ve çıktı JSON'u, engineVersion sabitleme, replay saklama ve saklama süresi.
6. Hile önleme: sonuçları yalnızca sunucu üretir; istemciden sonuç kabul edilmez; çoklu hesapla aynı ligde anlaşmalı transferi sınırlayan kurallar.
7. Kapasite tahmini: tek sunucuda (16 GB bellek) dakikada kaç maç; maç günü işinin süresi.
8. Offline ile online ayrımı: ayrı kayıt, ortak kod; offline kariyer online'a taşınmaz.
9. Kişisel veri: hangi veri tutulur, saklama, silme (KVKK ve GDPR başlıkları).
10. Riskler ve açık sorular.

Sonunda kullanıcının onaylaması gereken kararları listele ve BLOCKED ile onay bekle.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula (onaylanan kararları §10'a, sunucu teknolojisini §2'ye yaz).
```

## P24 — Motor CLI ve sunucu iskeleti

```text
INSTRUCTIONS.md ve docs/online-architecture.md dosyalarını oku ve kurallarına uy.
GÖREV P24 — Motor komut satırı aracı ve sunucu iskeleti. Önkoşul: P23 onaylandı.

YAPILACAKLAR
1. tools/bin/engine_cli.dart: standart girdiden MatchSetup JSON'u okur, maçı oynatır, MatchResult + replay'i (gzip, base64) standart çıktıya yazar. --version engineVersion basar. dart compile exe ile derlenir. Sözleşme testleri: aynı girdi -> aynı çıktı.
2. server/: onaylanan mimariye göre çözüm iskeleti (Api, Application, Domain, Infrastructure). Veritabanı migration aracı, Hangfire, SignalR hub iskeleti, sağlık uçları.
3. Kimlik: misafir cihaz hesabı -> erişim ve yenileme belirteci.
4. EngineRunner servisi: engine_cli süreç havuzu, zaman aşımı, yeniden deneme, engineVersion kontrolü.
5. Docker Compose: API + veritabanı. Entegrasyon testleri gerçek veritabanı kapsayıcısıyla.
6. packages/api_client (Dart): OpenAPI sözleşmesine göre istemci; ortam yapılandırması. İstemcide online giriş özellik bayrağının arkasında gizli.
7. INSTRUCTIONS §2, §3 ve §5'i sunucu tarafı için güncelle (C# kuralları, test komutu, klasör yapısı). tool/check.dart sunucu testlerini de çalıştırsın.

KABUL KRİTERLERİ
- docker compose up ile API ayağa kalkıyor; misafir hesap açılıyor; bir test ucu engine_cli ile maç simüle edip sonucu döndürüyor.
- Aynı MatchSetup istemcide (aynı platformda) ve engine_cli'de aynı skoru veriyor.
- Kalite kapısı (Dart + sunucu) yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P25 — Online ligler

```text
INSTRUCTIONS.md ve docs/online-architecture.md dosyalarını oku ve kurallarına uy.
GÖREV P25 — Online ligler. Önkoşul: P24.

YAPILACAKLAR
1. Lig oluşturma ve katılma (davet kodu ve açık eşleştirme), kulüp seçimi, ligin başlaması.
2. Günlük maç günü işi (Hangfire, lig saat dilimine göre): son teslimde kadro ve taktikleri kilitle, tüm maçları EngineRunner ile simüle et, sonuç ve replay'i sakla, tabloyu güncelle, SignalR ile duyur.
3. Kadro ve taktik gönderme uçları (son teslim kontrolüyle). Geçersiz veya eksik kadroda yardımcı düzeltir.
4. Pasif menajer: X gün giriş yoksa yardımcı yönetir; Y gün sonra kulüp boşa çıkar ve YZ devralır.
5. İstemci: online ana sayfa, lig lobisi, fikstür ve tablo, replay izleme (MatchFrameSource replay ile aynı maç ekranı), sonuç bildirimi.
6. Sezon sonu: sıralama ve kozmetik ödüller.
7. Yük testi betiği: 1.000 ligin maç gününün geliştirme makinesindeki süresini ölç ve raporla.

KAPSAM DIŞI: canlı maç içi müdahale. İlk online sürümde herkes sunucunun kaydını izler (K24).

KABUL KRİTERLERİ
- İki test hesabı aynı lige girip bir maç gününü uçtan uca yaşıyor (entegrasyon testi).
- İstemciden sonuç değiştirme denemesi reddediliyor (test).
- Son teslim, pasif menajer ve geçersiz kadro senaryoları testli.
- Kalite kapısı yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## P26 — Online pazar, sıralama, bildirim

```text
INSTRUCTIONS.md ve docs/online-architecture.md dosyalarını oku ve kurallarına uy.
GÖREV P26 — Online transfer pazarı, sıralama ve bildirimler. Önkoşul: P25.

YAPILACAKLAR
1. Online pazar: YZ havuzundan sabit fiyatlı liste + menajerler arası teklif. Anlaşmalı transferi önlemek için bedel, oyuncu değerinin belirli bir bandı içinde kalmalı; aynı iki menajer arasında dönem başına işlem sınırı.
2. Genel sıralama: menajer puanı (lig sonuçları, hedef başarısı).
3. Anlık bildirimler: maç sonucu, teklif, son teslim hatırlatması. Bildirim servisi anahtarları için BLOCKED. Bildirim tercihleri ekranı.
4. Menajer ve lig isimlerinde uygunsuz kelime filtresi; şikâyet ve engelleme.
5. Hesap silme ucu ve istemci akışı.
6. Hız sınırlama ve temel kötüye kullanım korumaları.

KABUL KRİTERLERİ
- Değer bandı dışındaki teklif reddediliyor; işlem sınırı çalışıyor (test).
- Hesap silme tüm kişisel veriyi kaldırıyor (test).
- Kalite kapısı yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Faz 6 — Tarayıcı

## P27 — Web sürümü

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P27 — Tarayıcı sürümü. Önkoşul: P21 (online varsa P25).

YAPILACAKLAR
1. Geniş ekran düzenleri: liste + ayrıntı iki sütun; maç ekranında saha yatay, yan panelde istatistik ve olaylar.
2. Fare ve klavye: üzerine gelme durumları, tekerlek kaydırma, kısayollar (Boşluk: duraklat; 1, 2, 3: hız; Esc: panel kapat).
3. Adres çubuğu yönlendirmesi ve geri düğmesi doğru çalışsın.
4. Web SaveStore: IndexedDB. Kayıt dosyasını dışa ve içe aktarma (cihazlar arası taşıma için).
5. Derleme: flutter build web --wasm; Safari ve Firefox için wasm izin listesi; JavaScript yedeği çalışıyor.
6. Ağır hesaplar parçalı çalışır (arayüz donmaz); açılış yükleme ekranı; PWA bildirimi ve ikonlar.
7. Barındırma notu (docs/hosting-web.md): statik dosyalar, önbellek başlıkları, içerik karmalı dosya adları. Online varsa API için CORS.

KABUL KRİTERLERİ
- Chrome, Safari ve Firefox'ta: yeni kariyer -> maç -> kayıt -> sayfayı yenile -> devam (elle doğrula, sonucu günlüğe yaz; otomatik test Chrome'da).
- 1280x800 ve 1920x1080'de düzenler taşmasız; 360 genişlikte mobil düzen korunuyor.
- İlk yükleme boyutunu ve süresini raporla.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Faz 7 — Windows

## P28 — Windows sürümü

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV P28 — Windows sürümü. Önkoşul: P27.
Windows derlemesi Windows makinesi ister. Bu makinede yapılamıyorsa CI iş akışını yaz ve BLOCKED ile bildir.

YAPILACAKLAR
1. Pencere: en küçük boyut 1024x640, boyut ve konum hatırlanır, başlık ve ikon.
2. Web'deki geniş ekran düzenleri ve klavye kısayolları aynen çalışır; tam ekran geçişi (F11).
3. Kayıt konumu: kullanıcı uygulama verisi klasörü. Kayıt dışa ve içe aktarma.
4. Paketleme: MSIX ve taşınabilir zip. Kod imzalama sertifikası için BLOCKED.
5. CI: Windows çalıştırıcısında derleme ve paketleme iş akışı.
6. docs/distribution-windows.md: doğrudan indirme, Microsoft Store, Steam ve itch.io için gerekenler; güncelleme yöntemi (ilk sürümde elle indirme bağlantısı).

KABUL KRİTERLERİ
- Windows'ta: kurulum -> yeni kariyer -> maç -> kayıt -> yeniden aç -> devam (elle doğrula, günlüğe yaz).
- Paketler üretiliyor veya eksik girdi BLOCKED olarak yazılı.
- dart run tool/check.dart --full yeşil.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

---

# Yardımcı promptlar

Köşeli parantezli yerleri doldurup kullan.

## PX1 — Hata düzeltme

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV — Hata düzeltme.
Belirti: [ne oluyor]
Beklenen: [ne olmalıydı]
Tekrar adımları: [adımlar, varsa tohum veya kayıt dosyası]

KURALLAR
- Önce hatayı yeniden üreten başarısız bir test yaz.
- Kök nedeni bir paragrafta açıkla, sonra en küçük düzeltmeyi yap.
- İlgisiz koda dokunma; başka sorun görürsen INSTRUCTIONS §11'e yaz.
- Aynı tohumla maç sonucu değişiyorsa engineVersion'ı artır ve kalite kapısını --full ile çalıştır.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## PX2 — Yeni özellik

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV — Yeni özellik: [ad]
Oyuncu için ne değişecek: [...]
Kapsam: [...]
Kapsam dışı: [...]

KURALLAR
- Önce özelliği INSTRUCTIONS §6.1 ilkeleriyle değerlendir: en çok 3-5 seçenek, etkisi görünür, yardımcıya bırakılabilir, baskın strateji yaratmaz, karar yükünü haftada 3'ün üzerine çıkarmaz. Uymuyorsa alternatif öner.
- Kabul kriterlerini ve dokunacağın dosyaları yaz, onayımı bekle, sonra uygula.
- Mevcut desenlere uy; yalnızca bu özelliğin dosyalarına dokun.
- Denge etkisi varsa sim_bench veya season_sim ile önce ve sonra ölç.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula (yol haritasına ve tasarım bölümüne ekle).
```

## PX3 — Refactor

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy.
GÖREV — Refactor: [hedef alan]
Neden: [okunabilirlik, performans, yinelenen kod...]

KURALLAR
- Davranış değişmez: önce mevcut davranışı kilitleyen testlerin yeterli olduğunu doğrula, eksikse ekle.
- Motor veya çekirdekte: refactor öncesi ve sonrası aynı tohumlarla 20 maçın skoru aynı olmalı.
- Genel arayüzleri değiştiriyorsan etkilenen yerleri listele ve onayımı bekle.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```

## PX4 — Senkron ve devir

```text
INSTRUCTIONS.md dosyasını oku.
GÖREV — INSTRUCTIONS.md dosyasını gerçek kodla eşitle. Kod değiştirme.

1. §2'yi pubspec dosyalarıyla, §3'ü klasör yapısı ve bağımlılık yönüyle, §6'yı EngineConfig ve BalanceConfig değerleriyle, §9'u gerçekte tamamlanan işlerle karşılaştır.
2. Farkları tablo olarak listele (bölüm, dosyada yazan, kodda olan).
3. Dosyayı kodla uyumlu hale getir. Kodun yanlış, dosyanın doğru olduğunu düşündüğün yerleri düzeltme; §11'e yaz.
4. Kalite kapısını çalıştır ve sonucu günlüğe ekle.
```

## PX5 — Denge ayarı

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §6.1 ve §6.10).
GÖREV — Denge ayarı.
Gözlem veya şikâyet: [ör. "yüksek pres her maçı kazandırıyor", "transferle çok kolay para kazanılıyor"]

KURALLAR
- Önce ölç: gözlemi sim_bench veya season_sim senaryosuyla sayıya dök. Doğrulanmıyorsa değişiklik yapma, bulguyu raporla.
- En az sayıda sabiti değiştir (EngineConfig veya BalanceConfig). Yeni kural ekleme.
- Önce ve sonra tablosu ver. INSTRUCTIONS §6.10 hedeflerinin tamamı korunmalı.
- Motor sabiti değiştiyse engineVersion'ı artır.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula (§6.10 "Ölçülen" sütunu dahil).
```

## PX6 — İsim paketi

```text
INSTRUCTIONS.md dosyasını oku ve kurallarına uy (özellikle §7).
GÖREV — Ekteki isim listesini veri paketine uygula.
Liste: [kulüp ve oyuncu isimleri; hangi kurgusal kulübe karşılık geldikleriyle]

KURALLAR
- Yalnızca overrides/names.json dosyasını değiştir. Kimliklere, niteliklere ve koda dokunma.
- Listede olmayan isim uydurma, listeyi "tamamlama". Eksik kalan yuvalar kurgusal isimle kalır.
- Logo, forma tasarımı, fotoğraf veya marka ekleme.
- Doğrulayıcıyı ve data_gen özetini çalıştır; uygulanan ve uygulanamayan satırları raporla.

Bitirirken INSTRUCTIONS §0.3 adımlarını uygula.
```
