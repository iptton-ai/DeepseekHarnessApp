import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory — svenska (sv) implementation (felkoder i parentes behålls).
class TrajectorySv implements TrajectoryL10n {
  const TrajectorySv();

  @override
  String get pageTitle => 'Spår';

  @override
  String turnsSummary(int turns, int between) =>
      '${_turns(turns)} · ${_between(between)}';

  @override
  String get scrollToTail => 'Hoppa till senaste';

  @override
  String get collapseAll => 'Fäll ihop alla';

  @override
  String get expandAll => 'Fäll ut alla';

  @override
  String get searchHint => 'Sök (typ/sammanfattning)';

  @override
  String get clearFilter => 'Rensa';

  @override
  String get emptyEvents => 'Inga spårhändelser än';

  @override
  String get noMatchingEvents => 'Inga matchande händelser';

  @override
  String get loadingOlder => 'Läser in…';

  @override
  String get loadOlder => 'Läs in tidigare';

  @override
  String turnAt(int turn) => 'Omgång $turn';

  @override
  String get turnFallback => 'Omgång';

  @override
  String get statusInProgress => 'Pågår';

  @override
  String get statusEnded => 'Avslutad';

  @override
  String rowCount(int rows) =>
      rows == 1 ? '1 rad' : '$rows rader';

  @override
  String betweenEvents(int count) => count == 1
      ? 'Händelse utanför omgång (1)'
      : 'Händelser utanför omgång ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…($chars tecken totalt, förkortat — använd ”Kopiera allt” för hela JSON)';

  @override
  String get timeLabel => 'Tid';

  @override
  String get elapsedLabel => 'Tidsåtgång';

  @override
  String get summaryLabel => 'Sammanfattning';

  @override
  String get rawJsonLabel => 'Rå JSON';

  @override
  String get copiedFullJson => 'Hela JSON är kopierad';

  @override
  String get copyAllLabel => 'Kopiera allt';

  @override
  String get roleUser => 'Användare';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get roleTool => 'Verktyg';

  @override
  String get roleCompaction => 'Komprimering';

  @override
  String get roleRetry => 'Nytt försök';

  @override
  String get roleError => 'Fel';

  @override
  String get roleOther => 'Övrigt';

  @override
  String get workflowMemberFallback => 'Medlem';

  @override
  String get turnAbortedTitle => 'Omgången stoppades';

  @override
  String get maxTokensTitle => 'Utdata nådde längdgränsen';

  @override
  String get sessionInterruptedTitle => 'Sessionen avbröts oväntat';

  @override
  String get hostCrashedDetail =>
      'Värden avslutades felaktigt; omgången slutade inte ordentligt';

  @override
  String get abortedByUser => 'Stoppad av användaren';

  @override
  String get abortedByParent => 'Stoppad av föräldrasessionen';

  @override
  String get hookStopped => 'Stoppad av hook';

  @override
  String hookStoppedReason(String reason) => 'Stoppad av hook: $reason';

  @override
  String get sessionDisposedDetail => 'Sessionen är frigjord';

  @override
  String get turnFailedFallback => 'Omgången misslyckades';

  @override
  String get untitledTodo => '(utan titel)';

  @override
  String get modeSendLabel => 'Skicka';

  @override
  String get modeSteerLabel => 'Mellaninlägg';

  @override
  String get errSteerUnavailable =>
      'Kan inte skicka mellaninlägg: den aktuella omgången har avslutats '
      'eller sessionen tar inte emot mellaninlägg (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'Sessionen är upptagen; försök igen strax (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Okänt kommando: bara kommandon i katalogen stöds (unknown-command)';

  @override
  String get errCommandError => 'Kommandot misslyckades (command-error)';

  @override
  String get errModelUnavailable =>
      'Den aktuella modellen kan inte dirigeras; kan inte skicka (model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Sessionen finns inte eller är borttagen (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Köposten finns inte; den kanske har hanterats redan '
      '(queue-item-not-found)';

  @override
  String get errCancelled => 'Åtgärden stoppad (cancelled)';

  @override
  String get errInternal => 'Internt fel; försök igen senare (internal)';

  @override
  String get errSendFailedFallback => 'Kunde inte skicka';

  @override
  String errSendFailedCode(String code) => 'Kunde inte skicka ($code)';

  static String _turns(int n) => n == 1 ? '1 omgång' : '$n omgångar';

  static String _between(int n) =>
      n == 1 ? '1 utanför omgång' : '$n utanför omgångar';
}
