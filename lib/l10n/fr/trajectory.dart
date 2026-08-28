import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间 fr 语言实现(术语对齐 dsh web client locale)。
class TrajectoryFr implements TrajectoryL10n {
  const TrajectoryFr();

  @override
  String get pageTitle => "Trajectoire";

  @override
  String turnsSummary(int turns, int between) =>
      "$turns ${turns == 1 ? 'tour' : 'tours'} · $between hors tour";

  @override
  String get scrollToTail => "Aller au plus récent";

  @override
  String get collapseAll => "Tout réduire";

  @override
  String get expandAll => "Tout développer";

  @override
  String get searchHint => "Rechercher (type/résumé)";

  @override
  String get clearFilter => "Effacer";

  @override
  String get emptyEvents =>
      "Aucun événement de trajectoire pour le moment";

  @override
  String get noMatchingEvents => "Aucun événement correspondant";

  @override
  String get loadingOlder => "Chargement…";

  @override
  String get loadOlder => "Charger les plus anciens";

  @override
  String turnAt(int turn) => "Tour $turn";

  @override
  String get turnFallback => "Tour";

  @override
  String get statusInProgress => "En cours";

  @override
  String get statusEnded => "Terminé";

  @override
  String rowCount(int rows) => "$rows ${rows == 1 ? 'ligne' : 'lignes'}";

  @override
  String betweenEvents(int count) =>
      "Événements hors tour ($count)";

  @override
  String jsonTruncated(int chars) =>
      "…($chars caractères au total, tronqué — utilisez « Tout copier » pour obtenir le JSON complet)";

  @override
  String get timeLabel => "Heure";

  @override
  String get elapsedLabel => "Durée";

  @override
  String get summaryLabel => "Résumé";

  @override
  String get rawJsonLabel => "JSON brut";

  @override
  String get copiedFullJson => "JSON complet copié";

  @override
  String get copyAllLabel => "Tout copier";

  // ── 行角色徽标 ──

  @override
  String get roleUser => "Utilisateur";

  @override
  String get roleAssistant => "Assistant";

  @override
  String get roleTool => "Outil";

  @override
  String get roleCompaction => "Compactage";

  @override
  String get roleRetry => "Nouvelle tentative";

  @override
  String get roleError => "Erreur";

  @override
  String get roleOther => "Autre";

  // ── 会话事件节点合成语 ──

  @override
  String get workflowMemberFallback => "Membre";

  @override
  String get turnAbortedTitle => "Tour arrêté";

  @override
  String get maxTokensTitle =>
      "La sortie a atteint la limite de longueur";

  @override
  String get sessionInterruptedTitle =>
      "Session interrompue de manière inattendue";

  @override
  String get hostCrashedDetail =>
      "L'hôte s'est terminé anormalement; le tour ne s'est pas achevé proprement";

  @override
  String get abortedByUser => "Arrêté par l'utilisateur";

  @override
  String get abortedByParent => "Arrêté par la session parent";

  @override
  String get hookStopped => "Arrêté par un hook";

  @override
  String hookStoppedReason(String reason) =>
      "Arrêté par un hook: $reason";

  @override
  String get sessionDisposedDetail => "Session libérée";

  @override
  String get turnFailedFallback => "Tour échoué";

  @override
  String get untitledTodo => "(sans titre)";

  // ── PromptMode 动作按钮 ──

  @override
  String get modeSendLabel => "Envoyer";

  @override
  String get modeSteerLabel => "Injecter";

  // ── 发送失败错误码映射 ──

  @override
  String get errSteerUnavailable =>
      "Impossible d'injecter: le tour en cours est terminé ou la session "
          "n'accepte pas d'injection (steer-unavailable)";

  @override
  String get errAgentBusy =>
      "La session est occupée; réessayez dans un instant (agent-busy)";

  @override
  String get errUnknownCommand =>
      "Commande inconnue: seules les commandes du catalogue sont prises en "
          "charge (unknown-command)";

  @override
  String get errCommandError =>
      "Échec de l'exécution de la commande (command-error)";

  @override
  String get errModelUnavailable =>
      "Le modèle actuel n'est pas routable; envoi impossible "
          "(model-unavailable)";

  @override
  String get errSessionNotFound =>
      "Session introuvable ou supprimée (session-not-found)";

  @override
  String get errQueueItemNotFound =>
      "Élément de file introuvable; il a peut-être déjà été traité "
          "(queue-item-not-found)";

  @override
  String get errCancelled => "Opération annulée (cancelled)";

  @override
  String get errInternal =>
      "Erreur interne; réessayez plus tard (internal)";

  @override
  String get errSendFailedFallback => "Échec de l'envoi";

  @override
  String errSendFailedCode(String code) =>
      "Échec de l'envoi ($code)";
}
