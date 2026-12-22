// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get holidayTitle => 'Her gün küçük bir test';

  @override
  String get holidaySubtitle => 'Bir konu seçin. Kısa turlarla oynayın.';

  @override
  String roundLabel(int number) {
    return 'Tur $number';
  }

  @override
  String get allQuestions => 'Tüm sorular';

  @override
  String get nextRound => 'Sonraki tur';

  @override
  String roundQuestions(int count) {
    return '$count soru';
  }

  @override
  String get browseQuizzes => 'Testlere göz at';

  @override
  String get searchQuizzes => 'Başlığa, açıklamaya veya kategoriye göre ara';

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyMedium => 'Orta';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get difficultyNightmare => 'Çok zor';

  @override
  String get categories => 'Kategoriler';

  @override
  String get catalogRoot => 'Tüm kategoriler';

  @override
  String catalogInventory(int packs, int questions) {
    return '$packs test · $questions soru';
  }

  @override
  String get catalogPreview =>
      'Koleksiyonun tamamı aktarılıyor. Yeni API\'de şimdilik yalnızca Evde Tek Başına 1 (1. bölüm) oynanabilir.';

  @override
  String get packPending => 'Oyun henüz bağlanmadı';

  @override
  String get noSearchResults => 'Aramanıza uyan test yok.';

  @override
  String get catalogTitle => 'Test kataloğu';

  @override
  String get galleryTitle => 'Örnek galerisi';

  @override
  String get joinAdmissionOnly =>
      'Bu kod yalnızca katılım içindir. Sunucu yetkisi vermez.';

  @override
  String get yourAnswer => 'Cevabınız';

  @override
  String get submitAnswer => 'Cevabı gönder';

  @override
  String get openGallery => 'Galeriyi aç';

  @override
  String get practiceUnranked => 'Alıştırma sıralamaya girmez';

  @override
  String get joinTitle => 'Canlı teste katıl';

  @override
  String inviteToken(String token) {
    return 'Davet kodu: $token';
  }

  @override
  String get english => 'English';

  @override
  String get russian => 'Русский';

  @override
  String get theme => 'Tema';

  @override
  String get lightTheme => 'Açık tema';

  @override
  String get darkTheme => 'Koyu tema';

  @override
  String get systemTheme => 'Sistem teması';

  @override
  String answer(String answer) {
    return 'Cevap: $answer';
  }

  @override
  String get correctAnswerLabel => 'Doğru cevap';

  @override
  String get displayName => 'Görünen ad';

  @override
  String get continueLabel => 'Devam et';

  @override
  String get startQuiz => 'Testi başlat';

  @override
  String get finishQuiz => 'Testi bitir';

  @override
  String get history => 'Sonuçlarım';

  @override
  String get noHistory => 'Henüz tamamlanmış test yok';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get loading => 'Yükleniyor…';

  @override
  String get submitting => 'Gönderiliyor…';

  @override
  String get finishing => 'Bitiriliyor…';

  @override
  String score(int score) {
    return 'Puan: $score';
  }

  @override
  String questionsCount(int count) {
    return '$count soru';
  }

  @override
  String get catalogEmpty => 'Henüz test yok.';

  @override
  String get catalogLoadError => 'Testler yüklenemedi.';

  @override
  String get historyLoadError => 'Geçmiş yüklenemedi.';

  @override
  String get resultsLoadError => 'Sonuçlar yüklenemedi.';

  @override
  String get journeyError => 'Devam edilemedi.';

  @override
  String get newQuiz => 'Yeni test';

  @override
  String get resumeAutoAdvance => 'Otomatik geçişi sürdür';

  @override
  String autoAdvanceIn(int seconds) {
    return '$seconds sn sonra · Duraklat';
  }

  @override
  String get studyLibrary => 'Çalışma kitaplığı';

  @override
  String get studyIntro =>
      'Konuyu örnekler ve bağlantılarla anlayın, sonra öğrendiklerinizi sınayın.';

  @override
  String get studyRead => 'Makaleyi oku';

  @override
  String get studyContents => 'İçindekiler';

  @override
  String studyPractice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
      one: '$count soru',
    );
    return 'Kendini sına · $_temp0';
  }

  @override
  String get studySources => 'Kaynaklar ve ek okuma';

  @override
  String get studyObjectives => 'Bu konudan sonra şunları yapabileceksiniz';

  @override
  String get studyUnranked => 'Konu testi';

  @override
  String get studyCorrect => 'Doğru';

  @override
  String get studyIncorrect => 'Nedenini anlayalım';

  @override
  String get studyPause => 'Geçişi duraklat';

  @override
  String get studyContinue => 'Devam et';

  @override
  String get studyNextSecond => 'Sonraki soru bir saniye içinde';

  @override
  String get studyComplete => 'Test tamamlandı';

  @override
  String get studyRetry => 'Tekrar dene';

  @override
  String get studyBackArticle => 'Makaleye dön';

  @override
  String get studyMissing => 'Makale bulunamadı';

  @override
  String get studyLoadError => 'Çalışma materyalleri yüklenemedi';

  @override
  String studyReadingMinutes(int minutes) {
    return '≈ $minutes dk okuma';
  }

  @override
  String studyScore(int correct, int total) {
    return '$correct / $total';
  }

  @override
  String get feedbackDeleteReport => 'Bildirim silinsin mi?';

  @override
  String get feedbackCancel => 'İptal';

  @override
  String get feedbackDelete => 'Sil';

  @override
  String get feedbackReport => 'Bildirim';

  @override
  String get feedbackScreenshotUnavailable => 'Ekran görüntüsü yok';

  @override
  String get feedbackClose => 'Kapat';

  @override
  String get feedbackAllQuizzes => 'Tüm testler';

  @override
  String get feedbackReports => 'Bildirimler';

  @override
  String get feedbackRefresh => 'Yenile';

  @override
  String get feedbackLogout => 'Çıkış yap';

  @override
  String get feedbackOperatorToken => 'Yönetici kodu';

  @override
  String get feedbackSignIn => 'Giriş yap';

  @override
  String get feedbackOpen => 'Açık';

  @override
  String get feedbackResolved => 'Çözüldü';

  @override
  String get feedbackAll => 'Tümü';

  @override
  String get feedbackOperationFailedCheckTheTokenAndRetry =>
      'İşlem başarısız. Kodu kontrol edip tekrar deneyin.';

  @override
  String get feedbackNoReports => 'Bildirim yok';

  @override
  String get feedbackResolve => 'Çözüldü olarak işaretle';

  @override
  String get feedbackReopen => 'Yeniden aç';

  @override
  String get feedbackPrevious => 'Önceki';

  @override
  String get feedbackNext => 'Sonraki';

  @override
  String get feedbackSendFeedback => 'Geri bildirim gönder';

  @override
  String get feedbackThankYouForYourFeedback =>
      'Geri bildiriminiz için teşekkürler';

  @override
  String get feedbackFeedback => 'Geri bildirim';

  @override
  String get feedbackApplicationProblem => 'Uygulama sorunu';

  @override
  String get feedbackQuestionProblem => 'Soru sorunu';

  @override
  String get feedbackSuggestion => 'Öneri';

  @override
  String get feedbackComment => 'Yorum';

  @override
  String get feedbackAttachScreenshot => 'Ekran görüntüsü ekle';

  @override
  String get feedbackScreenshotIncluded => 'Ekran görüntüsü eklenecek.';

  @override
  String get feedbackScreenshotUnavailableYouCanSendAComment =>
      'Ekran görüntüsü alınamadı. Yorum gönderebilirsiniz.';

  @override
  String get feedbackCouldNotSendYourTextIsSavedPleaseRetry =>
      'Gönderilemedi. Metniniz kaydedildi, tekrar deneyin.';

  @override
  String get feedbackSending => 'Gönderiliyor…';

  @override
  String get feedbackSend => 'Gönder';

  @override
  String get uiTopics => 'Konular';

  @override
  String get uiAtlases => 'Atlaslar';

  @override
  String get uiStudy => 'Çalışma';

  @override
  String get uiHistory => 'Sonuçlar';

  @override
  String get uiAthletes => 'Sporcular';

  @override
  String get uiNationalTeams => 'Millî takımlar';

  @override
  String get uiClubsAndVenues => 'Kulüpler ve stadyumlar';

  @override
  String get uiCollections => 'Koleksiyonlar';

  @override
  String get uiQuickPlay => 'Hızlı oyun';

  @override
  String get uiSearchResults => 'Arama sonuçları';

  @override
  String get uiSearchTopicsAtlasesAndGames => 'Konu, atlas ve oyun ara';

  @override
  String get uiSearchThisTopic => 'Bu konuda ara';

  @override
  String get uiClear => 'Temizle';

  @override
  String get uiSportDiscipline => 'Spor dalı';

  @override
  String get uiAllDisciplines => 'Tüm dallar';

  @override
  String get uiAllTopics => 'Tüm konular';

  @override
  String get uiTags => 'Etiketler';

  @override
  String get uiPractice => 'Alıştırma';

  @override
  String get uiTheory => 'Teori';

  @override
  String get uiSubtopic => 'Konu';

  @override
  String get uiAllSubtopics => 'Tüm konular';

  @override
  String get uiFlags => 'Bayraklar';

  @override
  String get uiSongs => 'Şarkılar';

  @override
  String get uiChildhood => 'Çocukluk';

  @override
  String get uiChooseATopic => 'Konu seçin';

  @override
  String get uiQuizByTags => 'Etiketlere göre test';

  @override
  String get uiMore => 'Daha fazla';

  @override
  String get uiCatalogFilters => 'Katalog filtreleri';

  @override
  String get uiSessionAndSettings => 'Oturum ve ayarlar';

  @override
  String get uiMap => 'Harita';

  @override
  String get uiLoadingMoreTopics => 'Diğer konular yükleniyor…';

  @override
  String get uiRetryLoadingMoreQuizzes =>
      'Diğer testleri yüklemeyi tekrar dene';

  @override
  String get uiNoGamesMatchYourSearch => 'Aramanıza uyan oyun yok';

  @override
  String get uiChooseAChapter => 'Bölüm seçin';

  @override
  String get uiNoMatches => 'Eşleşme yok';

  @override
  String get uiFindAChapter => 'Konu ara';

  @override
  String get uiFullQuiz => 'Testin tamamı';

  @override
  String get uiShuffle => 'Karıştır';

  @override
  String get uiExpert => 'Uzman';

  @override
  String get uiUnrated => 'Derecelendirilmemiş';

  @override
  String uiChaptersCount(int count) {
    return '$count bölüm';
  }

  @override
  String uiQuestionsCount(int count) {
    return '$count soru';
  }

  @override
  String get uiLanguageAndTheme => 'Dil ve tema';
}
