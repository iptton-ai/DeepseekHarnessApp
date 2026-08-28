import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory — dansk (da) implementation (fejlkoder i parenteser bevares).
class TrajectoryDa implements TrajectoryL10n {
  const TrajectoryDa();

  @override
  String get pageTitle => 'Forløb';

  @override
  String turnsSummary(int turns, int between) =>
      '${_turns(turns)} · ${_between(between)}';

  @override
  String get scrollToTail => 'Hop til det seneste';

  @override
  String get collapseAll => 'Fold alle sammen';

  @override
  String get expandAll => 'Fold alle ud';

  @override
  String get searchHint => 'Søg (type/resumé)';

  @override
  String get clearFilter => 'Ryd';

  @override
  String get emptyEvents => 'Ingen forløbshændelser endnu';

  @override
  String get noMatchingEvents => 'Ingen matchende hændelser';

  @override
  String get loadingOlder => 'Indlæser…';

  @override
  String get loadOlder => 'Indlæs tidligere';

  @override
  String turnAt(int turn) => 'Runde $turn';

  @override
  String get turnFallback => 'Runde';

  @override
  String get statusInProgress => 'I gang';

  @override
  String get statusEnded => 'Afsluttet';

  @override
  String rowCount(int rows) => rows == 1 ? '1 række' : '$rows rækker';

  @override
  String betweenEvents(int count) => count == 1
      ? 'Hændelse uden for runde (1)'
      : 'Hændelser uden for runder ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…($chars tegn i alt, forkortet — brug ”Kopiér alt” for hele JSON)';

  @override
  String get timeLabel => 'Tidspunkt';

  @override
  String get elapsedLabel => 'Varighed';

  @override
  String get summaryLabel => 'Resumé';

  @override
  String get rawJsonLabel => 'Rå JSON';

  @override
  String get copiedFullJson => 'Hele JSON er kopieret';

  @override
  String get copyAllLabel => 'Kopiér alt';

  @override
  String get roleUser => 'Bruger';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get roleTool => 'Værktøj';

  @override
  String get roleCompaction => 'Komprimering';

  @override
  String get roleRetry => 'Nyt forsøg';

  @override
  String get roleError => 'Fejl';

  @override
  String get roleOther => 'Andet';

  @override
  String get workflowMemberFallback => 'Medlem';

  @override
  String get turnAbortedTitle => 'Runden blev stoppet';

  @override
  String get maxTokensTitle => 'Outputtet nåede længdegrænsen';

  @override
  String get sessionInterruptedTitle =>
      'Sessionen blev uventet afbrudt';

  @override
  String get hostCrashedDetail =>
      'Værten afsluttede unormalt; runden sluttede ikke ordentligt';

  @override
  String get abortedByUser => 'Stoppet af brugeren';

  @override
  String get abortedByParent => 'Stoppet af den overordnede session';

  @override
  String get hookStopped => 'Stoppet af hook';

  @override
  String hookStoppedReason(String reason) =>
      'Stoppet af hook: $reason';

  @override
  String get sessionDisposedDetail => 'Sessionen er frigjort';

  @override
  String get turnFailedFallback => 'Runden mislykkedes';

  @override
  String get untitledTodo => '(uden titel)';

  @override
  String get modeSendLabel => 'Send';

  @override
  String get modeSteerLabel => 'Indspark';

  @override
  String get errSteerUnavailable =>
      'Kan ikke sende indspark: den aktuelle runde er afsluttet, eller '
      'sessionen modtager ikke indspark (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'Sessionen er optaget; prøv igen om lidt (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Ukendt kommando: kun kommandoer i kataloget understøttes '
      '(unknown-command)';

  @override
  String get errCommandError =>
      'Kommandoen mislykkedes (command-error)';

  @override
  String get errModelUnavailable =>
      'Den aktuelle model kan ikke routes; kan ikke sende (model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Sessionen findes ikke eller er slettet (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Køelementet findes ikke; det er muligvis allerede behandlet '
      '(queue-item-not-found)';

  @override
  String get errCancelled => 'Handlingen annulleret (cancelled)';

  @override
  String get errInternal =>
      'Intern fejl; prøv igen senere (internal)';

  @override
  String get errSendFailedFallback => 'Kunne ikke sende';

  @override
  String errSendFailedCode(String code) =>
      'Kunne ikke sende ($code)';

  static String _turns(int n) => n == 1 ? '1 runde' : '$n runder';

  static String _between(int n) =>
      n == 1 ? '1 uden for runde' : '$n uden for runder';
}
