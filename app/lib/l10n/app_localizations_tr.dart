// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Skoryo';

  @override
  String versionLabel(String version) {
    return 'Sürüm $version';
  }

  @override
  String get switchLanguage => 'İngilizceye geç';

  @override
  String get home => 'Ana Sayfa';

  @override
  String get squad => 'Kadro';

  @override
  String get tactic => 'Taktik';

  @override
  String get transfer => 'Transfer';

  @override
  String get club => 'Kulüp';

  @override
  String get clubName => 'Çınarlı SK';

  @override
  String get initials => 'ÇS';

  @override
  String get gameDate => '1 Temmuz';

  @override
  String get budget => 'Bütçe';

  @override
  String get sampleBudget => '₺2.500.000';

  @override
  String get advance => 'Devam';

  @override
  String get emptyHome => 'Kariyer başladığında kararların burada görünecek.';

  @override
  String get emptySquad => 'Kadroda henüz oyuncu yok.';

  @override
  String get emptyTactic => 'Henüz taktik seçilmedi.';

  @override
  String get emptyTransfer => 'Aktif teklif yok.';

  @override
  String get emptyClub => 'Kulüp bilgileri kariyer başladığında görünecek.';

  @override
  String get lightMode => 'Açık temaya geç';

  @override
  String get darkMode => 'Koyu temaya geç';

  @override
  String get gallery => 'Bileşen galerisi';

  @override
  String get condition => 'Kondisyon';

  @override
  String get morale => 'Moral';

  @override
  String get rating => 'Genel güç';

  @override
  String get sampleName => 'Örnek oyuncu';

  @override
  String get position => 'Merkez orta saha';

  @override
  String get press => 'Pres';

  @override
  String get low => 'Düşük';

  @override
  String get medium => 'Orta';

  @override
  String get high => 'Yüksek';

  @override
  String get lowHint => 'Enerjiyi korur.';

  @override
  String get mediumHint => 'Eforu dengeler.';

  @override
  String get highHint => 'Top kazanma ve yorgunluk artar.';

  @override
  String get talk => 'Takım konuşması';

  @override
  String get talkBody => 'Devre arasında takıma ne söyleyeceksin?';

  @override
  String get calm => 'Sakinleştir';

  @override
  String get motivate => 'Motive et';

  @override
  String get demand => 'Daha fazlasını iste';

  @override
  String get delegateChoice => 'Yardımcıya bırak';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get confirm => 'Onayla';

  @override
  String get career => 'Kariyer';

  @override
  String get managerProfile => 'Teknik direktör';

  @override
  String get choosePortrait => 'Portre seç';

  @override
  String get viewClubs => 'Kulüpleri gör';

  @override
  String get startingStrength => 'İlk 11 gücü';

  @override
  String get boardGoal => 'Yönetim hedefi';

  @override
  String get worldSettings => 'Dünya ayarları';

  @override
  String topRank(int rank) {
    return 'İlk $rank';
  }

  @override
  String portraitNumber(int number) {
    return 'Portre $number';
  }

  @override
  String seasonContributions(int goals, int assists) {
    return 'Bu sezon: $goals gol · $assists asist';
  }

  @override
  String get topScorers => 'Gol kralı';

  @override
  String get topAssisters => 'Asist lideri';

  @override
  String get newCareer => 'Yeni kariyer';

  @override
  String get managerName => 'Menajer adı';

  @override
  String get worldSeed => 'Dünya tohumu';

  @override
  String get chooseLeague => 'Lig seç';

  @override
  String get chooseClub => 'Kulüp seç';

  @override
  String get startCareer => 'Kariyere başla';

  @override
  String get nextMatch => 'Sıradaki maç';

  @override
  String get matchDay => 'Maç gününe git';

  @override
  String get playMatch => 'Maçı oyna';

  @override
  String get fullStandings => 'Tüm puan durumu';

  @override
  String get playedShort => 'O';

  @override
  String get goalDifferenceShort => 'AV';

  @override
  String get pointsShort => 'P';

  @override
  String tableRecord(int wins, int draws, int losses) {
    return '$wins galibiyet · $draws beraberlik · $losses mağlubiyet';
  }

  @override
  String tableGoals(int scored, int conceded) {
    return 'Atılan gol: $scored · Yenilen gol: $conceded';
  }

  @override
  String get standings => 'Puan durumu';

  @override
  String get points => 'Puan';

  @override
  String get saveGame => 'Kaydet';

  @override
  String get loadGame => 'Yükle';

  @override
  String get slot => 'Kayıt yuvası';

  @override
  String get emptySlot => 'Bu yuva boş.';

  @override
  String get storageError => 'Kayıt okunamadı veya yazılamadı.';

  @override
  String get invalidInput => 'Menajer adı ve tam sayı bir tohum gir.';

  @override
  String get training => 'İdman';

  @override
  String get trainingFocus => 'İdman odağı';

  @override
  String get intensity => 'Yoğunluk';

  @override
  String get assistant => 'Yardımcıya bırak';

  @override
  String get financials => 'Finans';

  @override
  String get trust => 'Yönetim güveni';

  @override
  String get fans => 'Taraftar desteği';

  @override
  String get price => 'Bilet fiyatı';

  @override
  String get sponsor => 'Sponsor seçimi';

  @override
  String offerDeadline(String day) {
    return 'Son yanıt günü: $day';
  }

  @override
  String get offerDefault =>
      'Süre dolarsa yardımcın sabit gelir teklifini kabul eder.';

  @override
  String get assistantSponsor => 'Yardımcın sabit gelir teklifini kabul etti.';

  @override
  String get fixedDeal => 'Sabit gelir';

  @override
  String get bonusDeal => 'Galibiyet primli';

  @override
  String get shortDeal => 'Kısa süreli';

  @override
  String get income => 'Gelir';

  @override
  String get payroll => 'Maaş gideri';

  @override
  String get pressRoom => 'Basın odası';

  @override
  String get targetRankLabel => 'Hedef sıra';

  @override
  String get squadSelection => 'İlk 11 ve yedekler';

  @override
  String get autoLineup => 'En iyi 11';

  @override
  String get invalidLineup => 'Maç için 11 uygun oyuncu ve 9 yedek gerekiyor.';

  @override
  String get formationLabel => 'Diziliş';

  @override
  String get lineupFit => 'Taktik uyumu';

  @override
  String get preset => 'Taktik ön ayarı';

  @override
  String get attributes => 'Nitelikler';

  @override
  String get quickMatch => 'Hızlı maç';

  @override
  String get pitchTab => 'Saha';

  @override
  String get statsTab => 'İstatistik';

  @override
  String get playersTab => 'Oyuncular';

  @override
  String get skipMatch => 'Sonuca git';

  @override
  String get endReport => 'Maç raporu';

  @override
  String get shots => 'Şut';

  @override
  String get passes => 'Pas';

  @override
  String get recoveries => 'Top kazanma';

  @override
  String get continueCareer => 'Kariyere dön';

  @override
  String get halfTimeTalk => 'Devre arası konuşması';

  @override
  String get keepCalm => 'Sakinleştir';

  @override
  String get inspire => 'Motive et';

  @override
  String get challenge => 'Sert çık';

  @override
  String get substitute => 'Oyuncu değiştir';

  @override
  String get pressShout => 'Baskıyı artır';

  @override
  String get holdShout => 'Topu tut';

  @override
  String get wideShout => 'Kanatları kullan';

  @override
  String get retreatShout => 'Geri çekil';

  @override
  String get seasonOver => 'Lig sezonu tamamlandı.';

  @override
  String get alreadyAnswered => 'Basın toplantısı tamamlandı.';

  @override
  String get loadAuto => 'Otomatik kaydı aç';

  @override
  String get sortBy => 'Sıralama';

  @override
  String get playerAge => 'Yaş';

  @override
  String get marketValue => 'Değer';

  @override
  String get playerWage => 'Haftalık maaş';

  @override
  String get seasonTarget => 'Sezon hedefi';

  @override
  String get dismissal => 'Yönetim sözleşmeni sonlandırdı.';

  @override
  String get takeJob => 'İş teklifleri';

  @override
  String get homeSide => 'İç saha';

  @override
  String get awaySide => 'Deplasman';

  @override
  String get availability => 'Oynayabilirlik';

  @override
  String get injured => 'Sakat';

  @override
  String get suspended => 'Cezalı';

  @override
  String get teamTalkSkip => 'Konuşmayı atla';

  @override
  String get loadFailed => 'Kariyer açılamadı.';

  @override
  String get back => 'Geri';

  @override
  String get slotSwap => 'Yer değiştirmek için iki oyuncu seç.';

  @override
  String get intensityHint =>
      'Yoğun idman gelişimi ve sakatlık riskini artırır.';

  @override
  String get tacticHint =>
      'Diziliş değişikliği uyumu 6 puan, ayar değişikliği 2 puan azaltır.';

  @override
  String get pressHint => 'Haftada en fazla iki röportaj.';

  @override
  String get seasonMatchReports => 'Bu sezonun maç raporları';

  @override
  String unreadReports(int count) {
    return 'Okunmamış rapor: $count';
  }

  @override
  String get firstReportHint => 'İlk maçtan sonra sonuç burada görünecek.';

  @override
  String get markReportRead => 'Okundu olarak işaretle';

  @override
  String get inbox => 'Gelen kutusu';

  @override
  String get replayLabel => 'Tekrar';

  @override
  String get matchSpeed => 'Maç hızı';

  @override
  String get focusOptions => 'Hücum,Savunma,Kondisyon,Taktik,Dinlenme';

  @override
  String get loadOptions => 'Hafif,Normal,Yoğun';

  @override
  String get priceOptions => 'Ekonomik,Standart,Premium';

  @override
  String get settingsTitles =>
      'Anlayış,Pres,Tempo,Genişlik,Pas tarzı,Savunma hattı';

  @override
  String get mentalityOptions =>
      'Çok savunmacı,Savunmacı,Dengeli,Hücumcu,Çok hücumcu';

  @override
  String get pressOptions => 'Düşük,Orta,Yüksek';

  @override
  String get tempoOptions => 'Yavaş,Normal,Hızlı';

  @override
  String get widthOptions => 'Dar,Normal,Geniş';

  @override
  String get passingOptions => 'Kısa,Karma,Uzun';

  @override
  String get lineOptions => 'Geride,Normal,Önde';

  @override
  String get attributeNames =>
      'Hız,Dayanıklılık,Güç,Pas,Şut,Top sürme,Top kapma,Pozisyon alma,Soğukkanlılık,Refleks,Yer tutma,El becerisi';

  @override
  String get eventNames =>
      'Gol,Korner,Değişiklik,Santra,İsabetli şut,İsabetsiz şut,Kurtarış,Faul,Sarı kart,Kırmızı kart,Ofsayt,Sakatlık,Penaltı,Kaçan penaltı,Devre arası,Maç sonu';

  @override
  String get finalRank => 'Bitiş sırası';

  @override
  String get champion => 'Şampiyon';

  @override
  String get promotedClubs => 'Yükselenler';

  @override
  String get relegatedClubs => 'Düşenler';

  @override
  String get nextSeason => 'Yeni sezona başla';

  @override
  String get seasonHistory => 'Sezon geçmişi';

  @override
  String get promotedLabel => 'Yükseldi';

  @override
  String get relegatedLabel => 'Küme düştü';

  @override
  String get yellowCards => 'Sarı kart';

  @override
  String get daysUnit => 'gün';

  @override
  String get matchesUnit => 'maç';
}
