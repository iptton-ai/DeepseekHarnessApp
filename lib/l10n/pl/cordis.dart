import 'package:singleman/l10n/sections/cordis.dart';

// cordis 命名空间波兰语(pl)实现;@pluginId、/name、wire 原值不翻译。

/// Polskie formy liczby: jeden (1) / dwa-cztery (2-4, bez 12-14) / pięć+.
String _p(int n, String one, String few, String many) {
  if (n == 1) return one;
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class CordisPl implements CordisL10n {
  const CordisPl();

  // ── 插件面板 ──
  @override
  String get pluginsTitle => 'Wtyczki';

  @override
  String runningCountShort(int count) => 'Uruchomione: $count';

  @override
  String get pendingApprovalChip => 'Oczekuje na zatwierdzenie';

  @override
  String get approvalRunAction => 'Uruchom';

  @override
  String get approvalUpdateAction => 'Zaktualizuj';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action — oczekuje na zatwierdzenie';

  @override
  String get declineAction => 'Odrzuć';

  @override
  String get trustAndApprove => 'Zaufaj i zatwierdź';

  @override
  String get approveAction => 'Zatwierdź';

  @override
  String headerCounts(int approvals, int running) =>
      'Oczekujące: $approvals · Działające: $running';

  @override
  String get refreshTooltip => 'Odśwież';

  @override
  String get fetchFailedFallback => 'Nie udało się pobrać';

  @override
  String get sectionThisSession => 'Ta sesja';

  @override
  String get sectionOtherSessions => 'Inne sesje';

  @override
  String get sectionAllPlugins => 'Wszystkie wtyczki';

  @override
  String sessionOwnerLine(String shortId) => 'Sesja $shortId';

  @override
  String get emptyInventory => 'Ten host nie ma wtyczek dynamicznych';

  @override
  String get runAction => 'Uruchom';

  @override
  String get updateAction => 'Zaktualizuj';

  @override
  String get stopAction => 'Zatrzymaj';

  @override
  String get removePluginTitle => 'Usuń wtyczkę';

  @override
  String removePluginBody(String pluginId, int versionCount) {
    if (versionCount == 1) {
      return 'Zostanie usunięta wtyczka $pluginId wraz z jej jedyną wersją. '
          'Tej operacji nie można cofnąć.';
    }
    return 'Zostaną usunięte wtyczka $pluginId i wszystkie jej $versionCount '
        '${_p(versionCount, 'wersja', 'wersje', 'wersji')}. '
        'Tej operacji nie można cofnąć.';
  }

  @override
  String get removeAction => 'Usuń';

  @override
  String get cancelAction => 'Anuluj';

  @override
  String approvalToast(String name) =>
      'Wtyczka „$name” prosi o zatwierdzenie';

  @override
  String get viewAction => 'Pokaż';

  // ── 子代理目录 ──
  @override
  String subagentsTotal(int count) =>
      '$count ${_p(count, 'podagent', 'podagenci', 'podagentów')}';

  @override
  String subagentsRunning(int count, int running) =>
      '$count ${_p(count, 'podagent', 'podagenci', 'podagentów')}, '
          'w tym uruchomione: $running';

  @override
  String get catalogTitle => 'Podagenci';

  @override
  String get parentUnavailableBanner =>
      'Sesja nadrzędna się zakończyła; podagenci są tylko do podglądu, '
          'kontynuacja niemożliwa';

  @override
  String get refreshFailedNote =>
      'Nie udało się odświeżyć katalogu — poniżej zawartość z ostatniego '
          'udanego wczytania';

  @override
  String get loadingSubagentsRow => 'Wczytywanie podagentów…';

  @override
  String get emptySubagentsRow => 'Nie ma jeszcze podagentów';

  @override
  String diagnosticLine(Object reason) => 'Diagnostyka ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Ten podagent jest niedostępny';

  @override
  String get modeContinuable => 'Wznawialny';

  @override
  String get modeOneShot => 'Jednorazowy';

  @override
  String get statusRunning => 'Działa';

  @override
  String get collapseBranchTooltip => 'Zwiń';

  @override
  String get expandBranchTooltip => 'Rozwiń podrzędne';

  @override
  String get sentToast => 'Wysłano';

  @override
  String get interruptRequestedToast => 'Wysłano żądanie przerwania';

  @override
  String get loadOlderButton => 'Wczytaj wcześniejsze';

  @override
  String partialEventsError(String error) =>
      'Nie wczytano części zdarzeń: $error';

  @override
  String get noEventsYet => 'Ten podagent nie ma jeszcze zdarzeń';

  @override
  String get viewRawEventsButton => 'Pokaż surowe zdarzenia';

  @override
  String get rawEventsTitle => 'Surowe zdarzenia';

  @override
  String get closeTooltip => 'Zamknij';

  @override
  String get emptyEventText => '(brak treści tekstowej)';

  @override
  String truncatedEventText(int total) =>
      '…(skrócono, łącznie $total ${_p(total, 'znak', 'znaki', 'znaków')})';

  @override
  String get roleUser => 'Użytkownik';

  @override
  String get roleAssistant => 'Asystent';

  @override
  String get retryAction => 'Ponów';

  @override
  String get composerRunningDisabled =>
      'Podagent działa; wprowadzanie jest wyłączone';

  @override
  String get interruptingLabel => 'Przerywanie…';

  @override
  String get oneShotEndedNote =>
      'To zapis jednorazowego wykonania; został zakończony i nie można go '
          'kontynuować';

  @override
  String get parentGoneNote =>
      'Sesja nadrzędna jest niedostępna; nie można kontynuować rozmowy';

  @override
  String get continueInputHint => 'Wiadomość uzupełniająca…';

  @override
  String get sendAction => 'Wyślij';

  // ── 命令与技能菜单 ──
  @override
  String get menuTitleCommandsSkills => 'Polecenia i umiejętności';

  @override
  String get menuTitleAll => 'Polecenia, umiejętności i wtyczki';

  @override
  String get searchCommandsSkillsHint => 'Szukaj poleceń lub umiejętności';

  @override
  String get searchAllHint => 'Szukaj poleceń, umiejętności lub wtyczek';

  @override
  String loadFailedMessage(String? detail) =>
      "Nie udało się wczytać: ${detail ?? 'nieznany błąd'}";

  @override
  String get groupCommandsHeader => 'Polecenia';

  @override
  String get groupSkillsHeader => 'Umiejętności';

  @override
  String get groupPluginsHeader => 'Wtyczki';

  @override
  String get emptyNoCommands =>
      'Brak dostępnych poleceń ani umiejętności';

  @override
  String get emptyNoMatches => 'Brak dopasowań';

  @override
  String inputHintSuffix(String hint) => 'Wejście: $hint';

  @override
  String get degradedAgentBusy =>
      'Ta sesja nie udostępnia poleceń (sesja podagenta)';

  @override
  String get degradedCatalogPrefix =>
      'Nie udało się wczytać katalogu poleceń';

  // ── 交互卡 ──
  @override
  String get approvalRespondFailed =>
      'Nie udało się przetworzyć zatwierdzenia. Spróbuj ponownie';

  @override
  String get approvalCardTitle => 'Żądanie zatwierdzenia';

  @override
  String get processingLabel => 'Przetwarzanie…';

  @override
  String get allowOnceAction => 'Zezwól jednorazowo';

  @override
  String get questionFormTitle => 'Pytanie agenta';

  @override
  String get laterAction => 'Później';

  @override
  String get submitAction => 'Wyślij';

  @override
  String get customAnswerHint => 'Własna odpowiedź (opcjonalnie)';

  @override
  String queueDockTitle(int count) => 'Kolejka wiadomości ($count)';

  @override
  String get removeItemTooltip => 'Usuń';

  @override
  String get steerTooltip => 'Wyślij jako wtrącenie';

  @override
  String get steerDisabledTooltip =>
      'Wtrącanie jest możliwe tylko podczas działania';

  @override
  String get previewEmptyMessage => '(brak treści wiadomości)';

  @override
  String get previewNonTextMessage => '(wiadomość nietekstowa)';
  @override
  String get degradedSkills => 'Nie udało się wczytać katalogu umiejętności; tylko polecenia';

}
