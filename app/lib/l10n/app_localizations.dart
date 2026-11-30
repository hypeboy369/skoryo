import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('tr'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'Skoryo'**
  String get appName;

  /// No description provided for @versionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String versionLabel(String version);

  /// No description provided for @switchLanguage.
  ///
  /// In tr, this message translates to:
  /// **'İngilizceye geç'**
  String get switchLanguage;

  /// No description provided for @home.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get home;

  /// No description provided for @squad.
  ///
  /// In tr, this message translates to:
  /// **'Kadro'**
  String get squad;

  /// No description provided for @tactic.
  ///
  /// In tr, this message translates to:
  /// **'Taktik'**
  String get tactic;

  /// No description provided for @transfer.
  ///
  /// In tr, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @club.
  ///
  /// In tr, this message translates to:
  /// **'Kulüp'**
  String get club;

  /// No description provided for @clubName.
  ///
  /// In tr, this message translates to:
  /// **'Çınarlı SK'**
  String get clubName;

  /// No description provided for @initials.
  ///
  /// In tr, this message translates to:
  /// **'ÇS'**
  String get initials;

  /// No description provided for @gameDate.
  ///
  /// In tr, this message translates to:
  /// **'1 Temmuz'**
  String get gameDate;

  /// No description provided for @budget.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe'**
  String get budget;

  /// No description provided for @sampleBudget.
  ///
  /// In tr, this message translates to:
  /// **'₺2.500.000'**
  String get sampleBudget;

  /// No description provided for @advance.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get advance;

  /// No description provided for @emptyHome.
  ///
  /// In tr, this message translates to:
  /// **'Kariyer başladığında kararların burada görünecek.'**
  String get emptyHome;

  /// No description provided for @emptySquad.
  ///
  /// In tr, this message translates to:
  /// **'Kadroda henüz oyuncu yok.'**
  String get emptySquad;

  /// No description provided for @emptyTactic.
  ///
  /// In tr, this message translates to:
  /// **'Henüz taktik seçilmedi.'**
  String get emptyTactic;

  /// No description provided for @emptyTransfer.
  ///
  /// In tr, this message translates to:
  /// **'Aktif teklif yok.'**
  String get emptyTransfer;

  /// No description provided for @emptyClub.
  ///
  /// In tr, this message translates to:
  /// **'Kulüp bilgileri kariyer başladığında görünecek.'**
  String get emptyClub;

  /// No description provided for @lightMode.
  ///
  /// In tr, this message translates to:
  /// **'Açık temaya geç'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In tr, this message translates to:
  /// **'Koyu temaya geç'**
  String get darkMode;

  /// No description provided for @gallery.
  ///
  /// In tr, this message translates to:
  /// **'Bileşen galerisi'**
  String get gallery;

  /// No description provided for @condition.
  ///
  /// In tr, this message translates to:
  /// **'Kondisyon'**
  String get condition;

  /// No description provided for @morale.
  ///
  /// In tr, this message translates to:
  /// **'Moral'**
  String get morale;

  /// No description provided for @rating.
  ///
  /// In tr, this message translates to:
  /// **'Genel güç'**
  String get rating;

  /// No description provided for @sampleName.
  ///
  /// In tr, this message translates to:
  /// **'Örnek oyuncu'**
  String get sampleName;

  /// No description provided for @position.
  ///
  /// In tr, this message translates to:
  /// **'Merkez orta saha'**
  String get position;

  /// No description provided for @press.
  ///
  /// In tr, this message translates to:
  /// **'Pres'**
  String get press;

  /// No description provided for @low.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get low;

  /// No description provided for @medium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get high;

  /// No description provided for @lowHint.
  ///
  /// In tr, this message translates to:
  /// **'Enerjiyi korur.'**
  String get lowHint;

  /// No description provided for @mediumHint.
  ///
  /// In tr, this message translates to:
  /// **'Eforu dengeler.'**
  String get mediumHint;

  /// No description provided for @highHint.
  ///
  /// In tr, this message translates to:
  /// **'Top kazanma ve yorgunluk artar.'**
  String get highHint;

  /// No description provided for @talk.
  ///
  /// In tr, this message translates to:
  /// **'Takım konuşması'**
  String get talk;

  /// No description provided for @talkBody.
  ///
  /// In tr, this message translates to:
  /// **'Devre arasında takıma ne söyleyeceksin?'**
  String get talkBody;

  /// No description provided for @calm.
  ///
  /// In tr, this message translates to:
  /// **'Sakinleştir'**
  String get calm;

  /// No description provided for @motivate.
  ///
  /// In tr, this message translates to:
  /// **'Motive et'**
  String get motivate;

  /// No description provided for @demand.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazlasını iste'**
  String get demand;

  /// No description provided for @delegateChoice.
  ///
  /// In tr, this message translates to:
  /// **'Yardımcıya bırak'**
  String get delegateChoice;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get confirm;

  /// No description provided for @career.
  ///
  /// In tr, this message translates to:
  /// **'Kariyer'**
  String get career;

  /// No description provided for @managerProfile.
  ///
  /// In tr, this message translates to:
  /// **'Teknik direktör'**
  String get managerProfile;

  /// No description provided for @choosePortrait.
  ///
  /// In tr, this message translates to:
  /// **'Portre seç'**
  String get choosePortrait;

  /// No description provided for @viewClubs.
  ///
  /// In tr, this message translates to:
  /// **'Kulüpleri gör'**
  String get viewClubs;

  /// No description provided for @startingStrength.
  ///
  /// In tr, this message translates to:
  /// **'İlk 11 gücü'**
  String get startingStrength;

  /// No description provided for @boardGoal.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim hedefi'**
  String get boardGoal;

  /// No description provided for @worldSettings.
  ///
  /// In tr, this message translates to:
  /// **'Dünya ayarları'**
  String get worldSettings;

  /// No description provided for @topRank.
  ///
  /// In tr, this message translates to:
  /// **'İlk {rank}'**
  String topRank(int rank);

  /// No description provided for @portraitNumber.
  ///
  /// In tr, this message translates to:
  /// **'Portre {number}'**
  String portraitNumber(int number);

  /// No description provided for @seasonContributions.
  ///
  /// In tr, this message translates to:
  /// **'Bu sezon: {goals} gol · {assists} asist'**
  String seasonContributions(int goals, int assists);

  /// No description provided for @topScorers.
  ///
  /// In tr, this message translates to:
  /// **'Gol kralı'**
  String get topScorers;

  /// No description provided for @topAssisters.
  ///
  /// In tr, this message translates to:
  /// **'Asist lideri'**
  String get topAssisters;

  /// No description provided for @newCareer.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kariyer'**
  String get newCareer;

  /// No description provided for @managerName.
  ///
  /// In tr, this message translates to:
  /// **'Menajer adı'**
  String get managerName;

  /// No description provided for @worldSeed.
  ///
  /// In tr, this message translates to:
  /// **'Dünya tohumu'**
  String get worldSeed;

  /// No description provided for @chooseLeague.
  ///
  /// In tr, this message translates to:
  /// **'Lig seç'**
  String get chooseLeague;

  /// No description provided for @chooseClub.
  ///
  /// In tr, this message translates to:
  /// **'Kulüp seç'**
  String get chooseClub;

  /// No description provided for @startCareer.
  ///
  /// In tr, this message translates to:
  /// **'Kariyere başla'**
  String get startCareer;

  /// No description provided for @nextMatch.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki maç'**
  String get nextMatch;

  /// No description provided for @matchDay.
  ///
  /// In tr, this message translates to:
  /// **'Maç gününe git'**
  String get matchDay;

  /// No description provided for @playMatch.
  ///
  /// In tr, this message translates to:
  /// **'Maçı oyna'**
  String get playMatch;

  /// No description provided for @fullStandings.
  ///
  /// In tr, this message translates to:
  /// **'Tüm puan durumu'**
  String get fullStandings;

  /// No description provided for @playedShort.
  ///
  /// In tr, this message translates to:
  /// **'O'**
  String get playedShort;

  /// No description provided for @goalDifferenceShort.
  ///
  /// In tr, this message translates to:
  /// **'AV'**
  String get goalDifferenceShort;

  /// No description provided for @pointsShort.
  ///
  /// In tr, this message translates to:
  /// **'P'**
  String get pointsShort;

  /// No description provided for @tableRecord.
  ///
  /// In tr, this message translates to:
  /// **'{wins} galibiyet · {draws} beraberlik · {losses} mağlubiyet'**
  String tableRecord(int wins, int draws, int losses);

  /// No description provided for @tableGoals.
  ///
  /// In tr, this message translates to:
  /// **'Atılan gol: {scored} · Yenilen gol: {conceded}'**
  String tableGoals(int scored, int conceded);

  /// No description provided for @standings.
  ///
  /// In tr, this message translates to:
  /// **'Puan durumu'**
  String get standings;

  /// No description provided for @points.
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get points;

  /// No description provided for @saveGame.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get saveGame;

  /// No description provided for @loadGame.
  ///
  /// In tr, this message translates to:
  /// **'Yükle'**
  String get loadGame;

  /// No description provided for @slot.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yuvası'**
  String get slot;

  /// No description provided for @emptySlot.
  ///
  /// In tr, this message translates to:
  /// **'Bu yuva boş.'**
  String get emptySlot;

  /// No description provided for @storageError.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt okunamadı veya yazılamadı.'**
  String get storageError;

  /// No description provided for @invalidInput.
  ///
  /// In tr, this message translates to:
  /// **'Menajer adı ve tam sayı bir tohum gir.'**
  String get invalidInput;

  /// No description provided for @training.
  ///
  /// In tr, this message translates to:
  /// **'İdman'**
  String get training;

  /// No description provided for @trainingFocus.
  ///
  /// In tr, this message translates to:
  /// **'İdman odağı'**
  String get trainingFocus;

  /// No description provided for @intensity.
  ///
  /// In tr, this message translates to:
  /// **'Yoğunluk'**
  String get intensity;

  /// No description provided for @assistant.
  ///
  /// In tr, this message translates to:
  /// **'Yardımcıya bırak'**
  String get assistant;

  /// No description provided for @financials.
  ///
  /// In tr, this message translates to:
  /// **'Finans'**
  String get financials;

  /// No description provided for @trust.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim güveni'**
  String get trust;

  /// No description provided for @fans.
  ///
  /// In tr, this message translates to:
  /// **'Taraftar desteği'**
  String get fans;

  /// No description provided for @price.
  ///
  /// In tr, this message translates to:
  /// **'Bilet fiyatı'**
  String get price;

  /// No description provided for @sponsor.
  ///
  /// In tr, this message translates to:
  /// **'Sponsor seçimi'**
  String get sponsor;

  /// No description provided for @offerDeadline.
  ///
  /// In tr, this message translates to:
  /// **'Son yanıt günü: {day}'**
  String offerDeadline(String day);

  /// No description provided for @offerDefault.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolarsa yardımcın sabit gelir teklifini kabul eder.'**
  String get offerDefault;

  /// No description provided for @assistantSponsor.
  ///
  /// In tr, this message translates to:
  /// **'Yardımcın sabit gelir teklifini kabul etti.'**
  String get assistantSponsor;

  /// No description provided for @fixedDeal.
  ///
  /// In tr, this message translates to:
  /// **'Sabit gelir'**
  String get fixedDeal;

  /// No description provided for @bonusDeal.
  ///
  /// In tr, this message translates to:
  /// **'Galibiyet primli'**
  String get bonusDeal;

  /// No description provided for @shortDeal.
  ///
  /// In tr, this message translates to:
  /// **'Kısa süreli'**
  String get shortDeal;

  /// No description provided for @income.
  ///
  /// In tr, this message translates to:
  /// **'Gelir'**
  String get income;

  /// No description provided for @payroll.
  ///
  /// In tr, this message translates to:
  /// **'Maaş gideri'**
  String get payroll;

  /// No description provided for @pressRoom.
  ///
  /// In tr, this message translates to:
  /// **'Basın odası'**
  String get pressRoom;

  /// No description provided for @targetRankLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hedef sıra'**
  String get targetRankLabel;

  /// No description provided for @squadSelection.
  ///
  /// In tr, this message translates to:
  /// **'İlk 11 ve yedekler'**
  String get squadSelection;

  /// No description provided for @autoLineup.
  ///
  /// In tr, this message translates to:
  /// **'En iyi 11'**
  String get autoLineup;

  /// No description provided for @invalidLineup.
  ///
  /// In tr, this message translates to:
  /// **'Maç için 11 uygun oyuncu ve 9 yedek gerekiyor.'**
  String get invalidLineup;

  /// No description provided for @formationLabel.
  ///
  /// In tr, this message translates to:
  /// **'Diziliş'**
  String get formationLabel;

  /// No description provided for @lineupFit.
  ///
  /// In tr, this message translates to:
  /// **'Taktik uyumu'**
  String get lineupFit;

  /// No description provided for @preset.
  ///
  /// In tr, this message translates to:
  /// **'Taktik ön ayarı'**
  String get preset;

  /// No description provided for @attributes.
  ///
  /// In tr, this message translates to:
  /// **'Nitelikler'**
  String get attributes;

  /// No description provided for @quickMatch.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı maç'**
  String get quickMatch;

  /// No description provided for @pitchTab.
  ///
  /// In tr, this message translates to:
  /// **'Saha'**
  String get pitchTab;

  /// No description provided for @statsTab.
  ///
  /// In tr, this message translates to:
  /// **'İstatistik'**
  String get statsTab;

  /// No description provided for @playersTab.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncular'**
  String get playersTab;

  /// No description provided for @skipMatch.
  ///
  /// In tr, this message translates to:
  /// **'Sonuca git'**
  String get skipMatch;

  /// No description provided for @endReport.
  ///
  /// In tr, this message translates to:
  /// **'Maç raporu'**
  String get endReport;

  /// No description provided for @shots.
  ///
  /// In tr, this message translates to:
  /// **'Şut'**
  String get shots;

  /// No description provided for @passes.
  ///
  /// In tr, this message translates to:
  /// **'Pas'**
  String get passes;

  /// No description provided for @recoveries.
  ///
  /// In tr, this message translates to:
  /// **'Top kazanma'**
  String get recoveries;

  /// No description provided for @continueCareer.
  ///
  /// In tr, this message translates to:
  /// **'Kariyere dön'**
  String get continueCareer;

  /// No description provided for @halfTimeTalk.
  ///
  /// In tr, this message translates to:
  /// **'Devre arası konuşması'**
  String get halfTimeTalk;

  /// No description provided for @keepCalm.
  ///
  /// In tr, this message translates to:
  /// **'Sakinleştir'**
  String get keepCalm;

  /// No description provided for @inspire.
  ///
  /// In tr, this message translates to:
  /// **'Motive et'**
  String get inspire;

  /// No description provided for @challenge.
  ///
  /// In tr, this message translates to:
  /// **'Sert çık'**
  String get challenge;

  /// No description provided for @substitute.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu değiştir'**
  String get substitute;

  /// No description provided for @pressShout.
  ///
  /// In tr, this message translates to:
  /// **'Baskıyı artır'**
  String get pressShout;

  /// No description provided for @holdShout.
  ///
  /// In tr, this message translates to:
  /// **'Topu tut'**
  String get holdShout;

  /// No description provided for @wideShout.
  ///
  /// In tr, this message translates to:
  /// **'Kanatları kullan'**
  String get wideShout;

  /// No description provided for @retreatShout.
  ///
  /// In tr, this message translates to:
  /// **'Geri çekil'**
  String get retreatShout;

  /// No description provided for @seasonOver.
  ///
  /// In tr, this message translates to:
  /// **'Lig sezonu tamamlandı.'**
  String get seasonOver;

  /// No description provided for @alreadyAnswered.
  ///
  /// In tr, this message translates to:
  /// **'Basın toplantısı tamamlandı.'**
  String get alreadyAnswered;

  /// No description provided for @loadAuto.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik kaydı aç'**
  String get loadAuto;

  /// No description provided for @sortBy.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama'**
  String get sortBy;

  /// No description provided for @playerAge.
  ///
  /// In tr, this message translates to:
  /// **'Yaş'**
  String get playerAge;

  /// No description provided for @marketValue.
  ///
  /// In tr, this message translates to:
  /// **'Değer'**
  String get marketValue;

  /// No description provided for @playerWage.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık maaş'**
  String get playerWage;

  /// No description provided for @seasonTarget.
  ///
  /// In tr, this message translates to:
  /// **'Sezon hedefi'**
  String get seasonTarget;

  /// No description provided for @dismissal.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim sözleşmeni sonlandırdı.'**
  String get dismissal;

  /// No description provided for @takeJob.
  ///
  /// In tr, this message translates to:
  /// **'İş teklifleri'**
  String get takeJob;

  /// No description provided for @homeSide.
  ///
  /// In tr, this message translates to:
  /// **'İç saha'**
  String get homeSide;

  /// No description provided for @awaySide.
  ///
  /// In tr, this message translates to:
  /// **'Deplasman'**
  String get awaySide;

  /// No description provided for @availability.
  ///
  /// In tr, this message translates to:
  /// **'Oynayabilirlik'**
  String get availability;

  /// No description provided for @injured.
  ///
  /// In tr, this message translates to:
  /// **'Sakat'**
  String get injured;

  /// No description provided for @suspended.
  ///
  /// In tr, this message translates to:
  /// **'Cezalı'**
  String get suspended;

  /// No description provided for @teamTalkSkip.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı atla'**
  String get teamTalkSkip;

  /// No description provided for @loadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kariyer açılamadı.'**
  String get loadFailed;

  /// No description provided for @back.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get back;

  /// No description provided for @slotSwap.
  ///
  /// In tr, this message translates to:
  /// **'Yer değiştirmek için iki oyuncu seç.'**
  String get slotSwap;

  /// No description provided for @intensityHint.
  ///
  /// In tr, this message translates to:
  /// **'Yoğun idman gelişimi ve sakatlık riskini artırır.'**
  String get intensityHint;

  /// No description provided for @tacticHint.
  ///
  /// In tr, this message translates to:
  /// **'Diziliş değişikliği uyumu 6 puan, ayar değişikliği 2 puan azaltır.'**
  String get tacticHint;

  /// No description provided for @pressHint.
  ///
  /// In tr, this message translates to:
  /// **'Haftada en fazla iki röportaj.'**
  String get pressHint;

  /// No description provided for @seasonMatchReports.
  ///
  /// In tr, this message translates to:
  /// **'Bu sezonun maç raporları'**
  String get seasonMatchReports;

  /// No description provided for @unreadReports.
  ///
  /// In tr, this message translates to:
  /// **'Okunmamış rapor: {count}'**
  String unreadReports(int count);

  /// No description provided for @firstReportHint.
  ///
  /// In tr, this message translates to:
  /// **'İlk maçtan sonra sonuç burada görünecek.'**
  String get firstReportHint;

  /// No description provided for @markReportRead.
  ///
  /// In tr, this message translates to:
  /// **'Okundu olarak işaretle'**
  String get markReportRead;

  /// No description provided for @inbox.
  ///
  /// In tr, this message translates to:
  /// **'Gelen kutusu'**
  String get inbox;

  /// No description provided for @replayLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get replayLabel;

  /// No description provided for @matchSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Maç hızı'**
  String get matchSpeed;

  /// No description provided for @focusOptions.
  ///
  /// In tr, this message translates to:
  /// **'Hücum,Savunma,Kondisyon,Taktik,Dinlenme'**
  String get focusOptions;

  /// No description provided for @loadOptions.
  ///
  /// In tr, this message translates to:
  /// **'Hafif,Normal,Yoğun'**
  String get loadOptions;

  /// No description provided for @priceOptions.
  ///
  /// In tr, this message translates to:
  /// **'Ekonomik,Standart,Premium'**
  String get priceOptions;

  /// No description provided for @settingsTitles.
  ///
  /// In tr, this message translates to:
  /// **'Anlayış,Pres,Tempo,Genişlik,Pas tarzı,Savunma hattı'**
  String get settingsTitles;

  /// No description provided for @mentalityOptions.
  ///
  /// In tr, this message translates to:
  /// **'Çok savunmacı,Savunmacı,Dengeli,Hücumcu,Çok hücumcu'**
  String get mentalityOptions;

  /// No description provided for @pressOptions.
  ///
  /// In tr, this message translates to:
  /// **'Düşük,Orta,Yüksek'**
  String get pressOptions;

  /// No description provided for @tempoOptions.
  ///
  /// In tr, this message translates to:
  /// **'Yavaş,Normal,Hızlı'**
  String get tempoOptions;

  /// No description provided for @widthOptions.
  ///
  /// In tr, this message translates to:
  /// **'Dar,Normal,Geniş'**
  String get widthOptions;

  /// No description provided for @passingOptions.
  ///
  /// In tr, this message translates to:
  /// **'Kısa,Karma,Uzun'**
  String get passingOptions;

  /// No description provided for @lineOptions.
  ///
  /// In tr, this message translates to:
  /// **'Geride,Normal,Önde'**
  String get lineOptions;

  /// No description provided for @attributeNames.
  ///
  /// In tr, this message translates to:
  /// **'Hız,Dayanıklılık,Güç,Pas,Şut,Top sürme,Top kapma,Pozisyon alma,Soğukkanlılık,Refleks,Yer tutma,El becerisi'**
  String get attributeNames;

  /// No description provided for @eventNames.
  ///
  /// In tr, this message translates to:
  /// **'Gol,Korner,Değişiklik,Santra,İsabetli şut,İsabetsiz şut,Kurtarış,Faul,Sarı kart,Kırmızı kart,Ofsayt,Sakatlık,Penaltı,Kaçan penaltı,Devre arası,Maç sonu'**
  String get eventNames;

  /// No description provided for @finalRank.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş sırası'**
  String get finalRank;

  /// No description provided for @champion.
  ///
  /// In tr, this message translates to:
  /// **'Şampiyon'**
  String get champion;

  /// No description provided for @promotedClubs.
  ///
  /// In tr, this message translates to:
  /// **'Yükselenler'**
  String get promotedClubs;

  /// No description provided for @relegatedClubs.
  ///
  /// In tr, this message translates to:
  /// **'Düşenler'**
  String get relegatedClubs;

  /// No description provided for @nextSeason.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sezona başla'**
  String get nextSeason;

  /// No description provided for @seasonHistory.
  ///
  /// In tr, this message translates to:
  /// **'Sezon geçmişi'**
  String get seasonHistory;

  /// No description provided for @promotedLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yükseldi'**
  String get promotedLabel;

  /// No description provided for @relegatedLabel.
  ///
  /// In tr, this message translates to:
  /// **'Küme düştü'**
  String get relegatedLabel;

  /// No description provided for @yellowCards.
  ///
  /// In tr, this message translates to:
  /// **'Sarı kart'**
  String get yellowCards;

  /// No description provided for @daysUnit.
  ///
  /// In tr, this message translates to:
  /// **'gün'**
  String get daysUnit;

  /// No description provided for @matchesUnit.
  ///
  /// In tr, this message translates to:
  /// **'maç'**
  String get matchesUnit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
