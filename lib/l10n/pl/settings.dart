import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间波兰语(pl)实现;provider、loopback、settings.yaml、
// model-unavailable 与命令样例原样保留。复数经本地 [_p] 分支。

/// Polskie formy liczby: jeden (1) / dwa-cztery (2-4, bez 12-14) / pięć+.
String _p(int n, String one, String few, String many) {
  if (n == 1) return one;
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class SettingsPl implements SettingsL10n {
  const SettingsPl();

  @override
  String get language => 'Język';

  // ---- 设置中心页框 ----
  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get refreshing => 'Odświeżanie…';

  @override
  String get refreshTooltip => 'Odśwież';

  @override
  String get sectionSession => 'Sesja';

  @override
  String get sectionConnection => 'Połączenie';

  @override
  String get sectionAppearance => 'Wygląd';

  @override
  String get sectionProviders => 'Dostawcy modeli';

  @override
  String get sectionGeneral => 'Ogólne';

  @override
  String get noProviders => 'Brak dostępnych dostawców';

  @override
  String reloadFailed(String detail) => 'Nie udało się odświeżyć: $detail';

  @override
  String operationFailed(String detail) => 'Operacja nieudana: $detail';

  @override
  String get conflictReloaded =>
      'Konfiguracja została zmieniona w innym miejscu; wczytano najnowszą wersję';

  // ---- 会话分区 ----
  @override
  String get pickModel => 'Wybór modelu';

  @override
  String get pickModelSubtitle =>
      'Model i poziom rozumowania dla bieżącej sesji';

  // ---- 连接分区 ----
  @override
  String get startPairing => 'Rozpocznij parowanie';

  @override
  String get startPairingSubtitle =>
      'Wygeneruj kod parowania do komputera z DSH';

  @override
  String get addHost => 'Dodaj hosta (parowanie)';

  @override
  String get addHostSubtitle =>
      'Wygeneruj kod parowania do innego komputera z DSH';

  @override
  String get deviceNameTitle => 'Nazwa urządzenia';

  @override
  String deviceNameWithValue(String value) => 'Nazwa urządzenia · $value';

  @override
  String get deviceNameSubtitle =>
      'Nazwa urządzenia pokazywana komputerowi podczas parowania';

  @override
  String get connected => 'Połączono';

  @override
  String connectedWith(String machine) => 'Połączono · $machine';

  @override
  String get connectedSessionsAvailable => 'Połączono · sesje dostępne';

  @override
  String get disconnected => 'Brak połączenia';

  @override
  String disconnectedWith(String machine) => '$machine · brak połączenia';

  @override
  String get reconnectingLost =>
      'Połączenie utracone, automatyczne ponowne łączenie';

  @override
  String get dshOnline => 'Usługa DSH online, sesje dostępne';

  @override
  String get tapToSwitchHost => 'Dotknij, aby przełączyć na tego hosta';

  @override
  String get reconnect => 'Połącz ponownie';

  @override
  String get removeHost => 'Usuń hosta';

  @override
  String removeHostActiveBody(String name) =>
      'Dane uwierzytelniające parowania „$name” zostaną usunięte; bieżące '
      'połączenie przełączy się na innego sparowanego hosta. Tej operacji '
      'nie można cofnąć.';

  @override
  String removeHostInactiveBody(String name) =>
      'Dane uwierzytelniające parowania „$name” zostaną usunięte. '
      'Tej operacji nie można cofnąć.';

  @override
  String get delete => 'Usuń';

  @override
  String get cancel => 'Anuluj';

  // ---- 提供方列表 ----
  @override
  String get routableBadge => 'Kierowalny';

  @override
  String get notConfigured => 'Nieskonfigurowano';

  @override
  String get customBadge => 'Własny';

  // ---- 通用分区 ----
  @override
  String get defaultPermissionPreset => 'Domyślny profil uprawnień';

  @override
  String permissionUpdatedTo(String preset) =>
      'Domyślny profil uprawnień zaktualizowano na: $preset';

  @override
  String get notSet => 'Nie ustawiono';

  // ---- 风险确认 ----
  @override
  String get dangerConfirmTitle => 'Potwierdzenie ryzyka: pełny dostęp';

  @override
  String get dangerConfirmBody =>
      '„Pełny dostęp” (danger-full-access) daje narzędziom nieograniczony '
      'dostęp do systemu plików i wykonywania poleceń oraz obejmuje '
      'wszystkie sesje utworzone później. Potwierdź, że rozumiesz '
      'i akceptujesz to ryzyko.';

  @override
  String get dangerConfirmAccept => 'Rozumiem ryzyko, kontynuuj';

  // ---- 提供方编辑二级页 ----
  @override
  String get apiKeyRequired => 'Wpisz klucz API';

  @override
  String get credentialRefMissing =>
      'Ten dostawca nie ma powiązanej referencji danych uwierzytelniających; '
      'nie można zapisać klucza';

  @override
  String get keySaved => 'Klucz zapisany';

  @override
  String get invalidBaseUrl => 'Wpisz poprawny adres HTTP lub HTTPS';

  @override
  String get baseUrlSaved => 'Base URL zapisany';

  @override
  String get modelsUpdated => 'Lista modeli zaktualizowana';

  @override
  String get deleteProvider => 'Usuń dostawcę';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', a także powiązaną referencję danych uwierzytelniających '
              '$credentialRef'
        : '';
    return 'Konfiguracja „$name” zostanie usunięta$refNote. '
        'Tej operacji nie można cofnąć.';
  }

  @override
  String get deleted => 'Usunięto';

  @override
  String get apiKeyLabel => 'Klucz API';

  @override
  String get configuredBadge => 'Skonfigurowano';

  @override
  String get apiKeyHint =>
      'Wpisz klucz, aby nadpisać (wartość tylko do zapisu, nigdy niepokazywana)';

  @override
  String get showKeyTooltip => 'Pokaż klucz';

  @override
  String get hideKeyTooltip => 'Ukryj klucz';

  @override
  String get saving => 'Zapisywanie…';

  @override
  String get saveKey => 'Zapisz klucz';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Zapisz Base URL';

  @override
  String get modelsLabel => 'Modele';

  @override
  String get noModels => 'Nie ma jeszcze modeli';

  @override
  String get discovering => 'Pobieranie…';

  @override
  String get discoverModelsAction => 'Pobierz dostępne modele';

  @override
  String discoverFailed(String detail) => 'Nie udało się pobrać: $detail';

  @override
  String get discoveredEmpty =>
      'Żądanie się powiodło, ale nie znaleziono użytecznych modeli';

  @override
  String get availableModelsLabel => 'Dostępne modele (zaznacz i zastosuj)';

  @override
  String get applying => 'Stosowanie…';

  @override
  String get applySelectedModels => 'Zastosuj wybrane modele';

  @override
  String get deleting => 'Usuwanie…';

  @override
  String get providerKeyConfigured => 'Klucz skonfigurowany';

  @override
  String get credentialsMissing => 'Brak danych uwierzytelniających';

  @override
  String get credentialsNoRef => 'Brak referencji danych uwierzytelniających';

  @override
  String get semanticCredentialsConfigured =>
      'Dane uwierzytelniające skonfigurowane';

  @override
  String get semanticCredentialsNone =>
      'Brak skonfigurowanych danych uwierzytelniających';

  // ---- 页面杂项 ----
  @override
  String get readOnlyNotice =>
      'Bieżąca konfiguracja jest tylko do odczytu; można ją przeglądać, '
      'ale nie zapisywać ani usuwać.';

  @override
  String get privilegeNote =>
      'Dostawcy modeli i ustawienia ogólne są dostępne tylko przy lokalnym '
      '(loopback) lub uwierzytelnionym zdalnym połączeniu desktopowym';

  @override
  String get retry => 'Ponów';

  // ---- 连接配置对话框 ----
  @override
  String get connectHostTitle => 'Połączenie z hostem DSH';

  @override
  String get connectLanHelper =>
      'Host LAN wymaga: dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Połącz';

  @override
  String get privilegeHiddenNote =>
      'Funkcja dostępna tylko przy lokalnym (loopback) połączeniu desktopowym';

  // ---- 模型选择器 ----
  @override
  String loadFailed(String error) => 'Nie udało się wczytać: $error';

  @override
  String get unroutableWarning =>
      'Bieżący provider nie jest kierowalny: wysyłka zwróci '
      'model-unavailable';

  @override
  String get reasoningEffortLabel => 'Poziom rozumowania';

  @override
  String get selectModel => 'Wybierz model';

  @override
  String get apply => 'Zastosuj';

  // ---- 设备名对话框 ----
  @override
  String get deviceNameInvalid =>
      'Nazwa nie może być pusta ani równa „localhost” (od 1 do 32 znaków)';

  @override
  String get deviceNameFieldLabel => 'Nazwa urządzenia';

  @override
  String get deviceNameHint => 'np. iPhone-Home albo Android-Pixel8';

  @override
  String get save => 'Zapisz';

  // ---- 主题行 ----
  @override
  String get themeSaveFailedRestored =>
      'Nie udało się zapisać motywu; przywrócono poprzedni wybór';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String themeSegmentSemantics(String label) => 'Motyw: $label';

  // ---- 首用引导 ----
  @override
  String get welcomeEyebrow => 'Twoje środowisko pracy AI';

  @override
  String get welcomeTitle => 'Witamy w DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP to klient Flutter dla desktopowego GUI dsh w dwóch wariantach: '
      'desktopowym i mobilnym. Desktop oferuje pełne obszary robocze '
      'i ustawienia; mobile zoptymalizowano pod dotyk — codzienne akcje na '
      'jedno dotknięcie; oba warianty korzystają z tych samych sesji '
      'i konfiguracji.';

  @override
  List<String> get welcomeTags => const <String>[
    'Desktop + mobile',
    'Synchronizacja sesji',
    'Optymalizacja dotykowa',
  ];

  @override
  String get connectStepEyebrow => 'Połączenia: jasne i pod kontrolą';

  @override
  String get connectStepTitle => 'Tryby połączenia';

  @override
  String get connectStepBody =>
      'Połączenie lokalne (loopback) lub uwierzytelnione zdalne odblokowuje '
      'pełne ustawienia, dane uwierzytelniające i konfigurację modeli. '
      'Nieuwierzytelnione połączenie LAN zachowuje podstawowe funkcje '
      'czatu, zatwierdzeń i kolejki; panele uprzywilejowane chowają się '
      'automatycznie. Przed połączeniem upewnij się, że ufasz hostowi.';

  @override
  List<String> get connectStepTags => const <String>[
    'Loopback · pełne funkcje',
    'Uwierzytelniony remote · pełne funkcje',
    'LAN · funkcje podstawowe',
  ];

  @override
  String get readyEyebrow => 'Wszystko gotowe';

  @override
  String get readyTitle => 'Zaczynajmy';

  @override
  String get readyBody =>
      'Utwórz lub wybierz sesję i zacznij rozmowę; obszary robocze przełączasz '
      'w panelu bocznym, a ustawienia — wygląd, połączenie i modele — '
      'zawsze znajdziesz na dole panelu bocznego. Miłej pracy!';

  @override
  List<String> get readyTags => const <String>[
    'Wybierz sesję',
    'Przełącz obszar roboczy',
    'Dostrajaj w każdej chwili',
  ];

  @override
  String get onboardingBack => 'Wstecz';

  @override
  String get onboardingNext => 'Dalej';

  @override
  String get onboardingFinish => 'Gotowe';

  // ---- 关注聚合弹窗 ----
  @override
  String get attentionTitle => 'Wymaga Twojej uwagi';

  @override
  String get attentionEmpty => 'Nie ma nic do załatwienia';

  @override
  String get attendLater => 'Później';

  @override
  String get awaitingApprovalAndAnswer => 'Czeka na zatwierdzenie i odpowiedź';

  @override
  String get awaitingApproval => 'Czeka na zatwierdzenie';

  @override
  String get awaitingAnswer => 'Czeka na odpowiedź';

  // ---- 任务面板 ----
  @override
  String get todoPanelTitle => 'Zadania';

  @override
  String todoDone(int n) =>
      '$n ${_p(n, 'ukończone', 'ukończone', 'ukończonych')}';

  @override
  String todoInProgress(int n) => '$n w toku';

  @override
  String todoPending(int n) => '$n w kolejce';

  @override
  String get todoSummaryEmpty => '0 zadań';

  // ---- 统计条 ----
  @override
  String statsTurnsSteps(int turns, int steps) =>
      '$turns ${_p(turns, 'tura', 'tury', 'tur')} · '
      '$steps ${_p(steps, 'krok', 'kroki', 'kroków')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Narzędzia $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT średnio $duration';

  @override
  String statsCacheHit(int percent) => 'Trafienia w cache: $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'Wejście $input · wyjście $output';

  // ---- 目录浏览弹层 ----
  @override
  String get chooseDirectory => 'Wybór katalogu';

  @override
  String get closeTooltip => 'Zamknij';

  @override
  String get homeCrumb => 'Dom';

  @override
  String get showHiddenEntries => 'Pokazuj ukryte elementy';

  @override
  String get folderNameHint => 'Nazwa nowego folderu';

  @override
  String get createFolder => 'Utwórz';

  @override
  String get chooseThisDirectory => 'Wybierz ten katalog';

  @override
  String get directoryEmpty => 'Ten katalog jest pusty';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Uwzględniaj myślenie i narzędzia';
  @override
  String get selectAuxiliarySubtitle =>
      'Po włączeniu zaznaczanie obejmie tekst procesu myślenia i wywołań narzędzi';

  // ---- widok kroków pracy ----
  @override
  String get transcriptViewTitle => 'Szczegóły pracy';

  @override
  String get transcriptViewSubtitle =>
      'Wybierz, ile szczegółów wywołań narzędzi pokazywać';

  @override
  String get transcriptModeCompact => 'Kompaktowo';

  @override
  String get transcriptModeStandard => 'Standardowo';

  @override
  String get transcriptModeDetailed => 'Szczegółowo';

  @override
  String get transcriptModeVerbose => 'W pełni rozwinięte';
}
