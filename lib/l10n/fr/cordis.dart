import 'package:singleman/l10n/sections/cordis.dart';

// cordis 命名空间 fr 语言实现(术语对齐 dsh web ui-subagent / ui-commands 词表)。
class CordisFr implements CordisL10n {
  const CordisFr();

  @override
  String get pluginsTitle => "Plugins";

  @override
  String runningCountShort(int count) => "$count en cours";

  @override
  String get pendingApprovalChip => "À approuver";

  @override
  String get approvalRunAction => "Exécuter";

  @override
  String get approvalUpdateAction => "Mettre à jour";

  @override
  String approvalLine(String pluginId, String action) =>
      "$pluginId · $action — approbation demandée";

  @override
  String get declineAction => "Refuser";

  @override
  String get trustAndApprove => "Faire confiance et approuver";

  @override
  String get approveAction => "Approuver";

  @override
  String headerCounts(int approvals, int running) =>
      "$approvals à approuver · $running en cours";

  @override
  String get refreshTooltip => "Actualiser";

  @override
  String get fetchFailedFallback => "Échec de la récupération";

  @override
  String get sectionThisSession => "Cette session";

  @override
  String get sectionOtherSessions => "Autres sessions";

  @override
  String get sectionAllPlugins => "Tous les plugins";

  @override
  String sessionOwnerLine(String shortId) => "Session $shortId";

  @override
  String get emptyInventory =>
      "Aucun plugin dynamique sur cet hôte";

  @override
  String get runAction => "Exécuter";

  @override
  String get updateAction => "Mettre à jour";

  @override
  String get stopAction => "Arrêter";

  @override
  String get removePluginTitle => "Supprimer le plugin";

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      "Supprime $pluginId et ses $versionCount versions. Cette action est irréversible.";

  @override
  String get removeAction => "Supprimer";

  @override
  String get cancelAction => "Annuler";

  @override
  String approvalToast(String name) =>
      "Le plugin « $name » demande une approbation";

  @override
  String get viewAction => "Afficher";

  @override
  String subagentsTotal(int count) => count == 1
      ? "1 sous-agent"
      : "$count sous-agents";

  @override
  String subagentsRunning(int count, int running) => count == 1
      ? "1 sous-agent, $running en cours"
      : "$count sous-agents, $running en cours";

  @override
  String get catalogTitle => "Sous-agents";

  @override
  String get parentUnavailableBanner =>
      "La session parent est terminée; les sous-agents sont en lecture seule "
          "et ne peuvent pas continuer";

  @override
  String get refreshFailedNote =>
      "Échec de l'actualisation du catalogue — le dernier contenu connu est affiché ci-dessous";

  @override
  String get loadingSubagentsRow => "Chargement des sous-agents…";

  @override
  String get emptySubagentsRow => "Aucun sous-agent";

  @override
  String diagnosticLine(Object reason) => "Diagnostic ($reason)";

  @override
  String get diagnosticUnavailableSubtitle =>
      "Ce sous-agent est indisponible";

  @override
  String get modeContinuable => "Poursuivable";

  @override
  String get modeOneShot => "Ponctuel";

  @override
  String get statusRunning => "En cours";

  @override
  String get collapseBranchTooltip => "Réduire";

  @override
  String get expandBranchTooltip => "Développer les enfants";

  @override
  String get sentToast => "Envoyé";

  @override
  String get interruptRequestedToast => "Interruption demandée";

  @override
  String get loadOlderButton => "Charger les plus anciens";

  @override
  String partialEventsError(String error) =>
      "Certains événements n'ont pas été chargés: $error";

  @override
  String get noEventsYet =>
      "Ce sous-agent n'a encore aucun événement";

  @override
  String get viewRawEventsButton => "Voir les événements bruts";

  @override
  String get rawEventsTitle => "Événements bruts";

  @override
  String get closeTooltip => "Fermer";

  @override
  String get emptyEventText => "(aucun contenu textuel)";

  @override
  String truncatedEventText(int total) =>
      "…(tronqué; $total caractères au total)";

  @override
  String get roleUser => "Utilisateur";

  @override
  String get roleAssistant => "Assistant";

  @override
  String get retryAction => "Réessayer";

  @override
  String get composerRunningDisabled =>
      "Sous-agent en cours d'exécution — la saisie est désactivée";

  @override
  String get interruptingLabel => "Interruption…";

  @override
  String get oneShotEndedNote =>
      "Enregistrement d'une exécution ponctuelle. Terminé, il ne peut pas "
          "continuer";

  @override
  String get parentGoneNote =>
      "Session parent indisponible; impossible de poursuivre ce sous-agent";

  @override
  String get continueInputHint => "Message de relance…";

  @override
  String get sendAction => "Envoyer";

  @override
  String get menuTitleCommandsSkills => "Commandes & Skills";

  @override
  String get menuTitleAll => "Commandes, Skills & Plugins";

  @override
  String get searchCommandsSkillsHint =>
      "Rechercher des commandes ou des skills";

  @override
  String get searchAllHint =>
      "Rechercher des commandes, skills ou plugins";

  @override
  String loadFailedMessage(String? detail) =>
      "Échec du chargement: ${detail ?? 'erreur inconnue'}";

  @override
  String get groupCommandsHeader => "Commandes";

  @override
  String get groupSkillsHeader => "Skills";

  @override
  String get groupPluginsHeader => "Plugins";

  @override
  String get emptyNoCommands =>
      "Aucune commande ni skill disponible";

  @override
  String get emptyNoMatches => "Aucune correspondance";

  @override
  String inputHintSuffix(String hint) => "Entrée: $hint";

  @override
  String get degradedAgentBusy =>
      "Cette session ne fournit aucune commande (session sous-agent)";

  @override
  String get degradedCatalogPrefix =>
      "Échec du chargement du catalogue de commandes";

  @override
  String get approvalRespondFailed =>
      "Impossible de traiter l'approbation. Veuillez réessayer";

  @override
  String get approvalCardTitle => "Demande d'approbation";

  @override
  String get processingLabel => "Traitement…";

  @override
  String get allowOnceAction => "Autoriser une fois";

  @override
  String get questionFormTitle => "Question de l'agent";

  @override
  String get laterAction => "Plus tard";

  @override
  String get submitAction => "Soumettre";

  @override
  String get customAnswerHint =>
      "Ajouter une réponse personnalisée (facultatif)";

  @override
  String queueDockTitle(int count) =>
      "Messages en attente ($count)";

  @override
  String get removeItemTooltip => "Retirer";

  @override
  String get steerTooltip => "Injecter";

  @override
  String get steerDisabledTooltip =>
      "L'injection n'est possible qu'en cours d'exécution";

  @override
  String get previewEmptyMessage => "(corps de message vide)";

  @override
  String get previewNonTextMessage => "(message non textuel)";
  @override
  String get degradedSkills => 'Échec du chargement du catalogue de compétences ; commandes uniquement';

}
