import 'package:singleman/l10n/sections/trajectory.dart';

// nl 语言实现:trajectory 命名空间(traject/beurt;错误码括号原样保留;
// steer 统一译为 bijsturen)。
class TrajectoryNl implements TrajectoryL10n {
  const TrajectoryNl();

  @override
  String get pageTitle => 'Traject';

  @override
  String turnsSummary(int turns, int between) =>
      '$turns ${turns == 1 ? 'beurt' : 'beurten'} · $between buiten de beurt';

  @override
  String get scrollToTail => 'Naar het laatste';

  @override
  String get collapseAll => 'Alles inklappen';

  @override
  String get expandAll => 'Alles uitklappen';

  @override
  String get searchHint => 'Zoeken (type/samenvatting)';

  @override
  String get clearFilter => 'Wissen';

  @override
  String get emptyEvents => 'Nog geen trajectgebeurtenissen';

  @override
  String get noMatchingEvents =>
      'Geen overeenkomende gebeurtenissen';

  @override
  String get loadingOlder => 'Laden…';

  @override
  String get loadOlder => 'Eerder laden';

  @override
  String turnAt(int turn) => 'Beurt $turn';

  @override
  String get turnFallback => 'Beurt';

  @override
  String get statusInProgress => 'Bezig';

  @override
  String get statusEnded => 'Afgerond';

  @override
  String rowCount(int rows) => '$rows ${rows == 1 ? 'rij' : 'rijen'}';

  @override
  String betweenEvents(int count) =>
      'Gebeurtenissen buiten de beurt ($count)';

  @override
  String jsonTruncated(int chars) =>
      '…(in totaal $chars tekens, afgekapt — gebruik “Alles kopiëren” voor de volledige JSON)';

  @override
  String get timeLabel => 'Tijd';

  @override
  String get elapsedLabel => 'Duur';

  @override
  String get summaryLabel => 'Samenvatting';

  @override
  String get rawJsonLabel => 'Ruwe JSON';

  @override
  String get copiedFullJson => 'Volledige JSON gekopieerd';

  @override
  String get copyAllLabel => 'Alles kopiëren';

  @override
  String get roleUser => 'Gebruiker';

  @override
  String get roleAssistant => 'Assistent';

  @override
  String get roleTool => 'Hulpmiddel';

  @override
  String get roleCompaction => 'Comprimeren';

  @override
  String get roleRetry => 'Opnieuw proberen';

  @override
  String get roleError => 'Fout';

  @override
  String get roleOther => 'Overig';

  @override
  String get workflowMemberFallback => 'Lid';

  @override
  String get turnAbortedTitle => 'Beurt gestopt';

  @override
  String get maxTokensTitle =>
      'De uitvoer heeft de lengtelimiet bereikt';

  @override
  String get sessionInterruptedTitle =>
      'Sessie onverwacht onderbroken';

  @override
  String get hostCrashedDetail =>
      'De host is abnormaal afgesloten; de beurt eindigde niet netjes';

  @override
  String get abortedByUser => 'Door gebruiker gestopt';

  @override
  String get abortedByParent => 'Door hoofdsessie gestopt';

  @override
  String get hookStopped => 'Door hook gestopt';

  @override
  String hookStoppedReason(String reason) =>
      'Door hook gestopt: $reason';

  @override
  String get sessionDisposedDetail => 'Sessie vrijgegeven';

  @override
  String get turnFailedFallback => 'Beurt mislukt';

  @override
  String get untitledTodo => '(zonder titel)';

  @override
  String get modeSendLabel => 'Verzenden';

  @override
  String get modeSteerLabel => 'Bijsturen';

  @override
  String get errSteerUnavailable =>
      'Kan niet bijsturen: de huidige beurt is afgelopen of de sessie accepteert '
          'geen bijsturing (steer-unavailable)';

  @override
  String get errAgentBusy =>
      'De sessie is bezig; probeer het zo dadelijk opnieuw (agent-busy)';

  @override
  String get errUnknownCommand =>
      'Onbekende opdracht: alleen opdrachten uit de catalogus worden ondersteund '
          '(unknown-command)';

  @override
  String get errCommandError =>
      'Uitvoering van opdracht mislukt (command-error)';

  @override
  String get errModelUnavailable =>
      'Het huidige model kan niet worden gerouteerd; verzenden is niet mogelijk '
          '(model-unavailable)';

  @override
  String get errSessionNotFound =>
      'Sessie niet gevonden of verwijderd (session-not-found)';

  @override
  String get errQueueItemNotFound =>
      'Wachtrij-item niet gevonden; het is misschien al verwerkt '
          '(queue-item-not-found)';

  @override
  String get errCancelled => 'Bewerking geannuleerd (cancelled)';

  @override
  String get errInternal =>
      'Interne fout; probeer het later opnieuw (internal)';

  @override
  String get errSendFailedFallback => 'Verzenden mislukt';

  @override
  String errSendFailedCode(String code) => 'Verzenden mislukt ($code)';
}
