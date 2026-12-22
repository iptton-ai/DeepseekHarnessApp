import 'package:singleman/l10n/sections/chat.dart';

// chat 命名空间 fr 语言实现(术语沿用 dsh web 客户端词表;vouvoiement)。
class ChatFr implements ChatL10n {
  const ChatFr();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable =>
      "Le canal d'approbation est actuellement indisponible";
  @override
  String get approvalLateProcessed =>
      "Cette approbation a déjà été traitée (réponse tardive)";
  @override
  String get approvalRejectedFormat =>
      "Réponse d'approbation rejetée: format de réponse invalide";
  @override
  String approvalSendFailed(Object error) =>
      "Échec de l'envoi de la réponse d'approbation: $error";
  @override
  String get questionChannelUnavailable =>
      "Le canal d'interaction est indisponible";
  @override
  String answerIncomplete(String detail) => "Réponse incomplète: $detail";
  @override
  String get questionLateProcessed =>
      "Cette question a déjà été traitée (réponse tardive)";
  @override
  String get answerRejectedFormat =>
      "Réponse rejetée: format de réponse invalide";
  @override
  String answerSendFailed(Object error) =>
      "Échec de l'envoi de la réponse: $error";
  @override
  String get queueRemoveFailed =>
      "Suppression impossible: ce message a peut-être déjà commencé à partir";
  @override
  String get steerApplyFailed =>
      "Injection impossible: ce message a peut-être déjà commencé à partir";
  @override
  String get imagesNotSupported =>
      "L'envoi d'images n'est pas pris en charge sur cette connexion";

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => "Paramètres";
  @override
  String get newSessionTooltip => "Nouvelle session";
  @override
  String get sessionListTooltip => "Liste des sessions";
  @override
  String get expandSidebarTooltip => "Ouvrir la barre latérale";
  @override
  String get collapseSidebarTooltip => "Réduire la barre latérale";
  @override
  String get newSessionHereTooltip =>
      "Nouvelle session (espace de travail actuel)";
  @override
  String get newWorkspaceTooltip => "Nouvel espace de travail";
  @override
  String get selectSessionFirst => "Sélectionnez d'abord une session";
  @override
  String get searchHint => "Rechercher des sessions ou des espaces de travail";
  @override
  String get closeSearchTooltip => "Fermer la recherche";
  @override
  String get addWorkspaceTooltip => "Ajouter un espace de travail";
  @override
  String orderModeTooltip(String modeLabel) => "Tri: $modeLabel";
  @override
  String groupModeTooltip(String modeLabel) => "Regroupement: $modeLabel";

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => "Recherche…";
  @override
  String get remoteSearchUnavailable =>
      "Recherche de contenu indisponible; seules les correspondances de titre sont affichées";
  @override
  String searchResultLimit(int count) =>
      "Seuls les $count premiers résultats sont affichés";

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => "Déconnecté: $reason";
  @override
  String get connectionDownNotice =>
      "Connexion interrompue. Brouillon enregistré; renvoyez-le une fois la connexion rétablie";
  @override
  String get connectionConnectingNotice =>
      "Connexion à l'hôte en cours; le brouillon reste modifiable";
  @override
  String get reconnectNow => "Se reconnecter maintenant";
  @override
  String get phaseConnected => "Connecté";
  @override
  String get phaseConnecting => "Connexion";
  @override
  String get phaseDisconnected => "Déconnecté · nouvelle tentative";
  @override
  String connectedGeneration(int generation) =>
      "Connecté · génération de connexion $generation";

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      "Impossible de charger l'historique pour le moment";
  @override
  String get reloadAction => "Recharger";
  @override
  String historyLoadFailed(Object error) =>
      "Échec du chargement de l'historique: $error";
  @override
  String get historyLoadFailedPrefix => "Échec du chargement de l'historique:";
  @override
  String forkFailed(Object error) => "Échec de la duplication: $error";

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => "Renommer";
  @override
  String get forkHereAction => "Dupliquer ici";
  @override
  String get exportZipAction => "Exporter en ZIP";
  @override
  String get renameSessionTitle => "Renommer la session";
  @override
  String get newTitleHint => "Nouveau titre";
  @override
  String get cancelAction => "Annuler";
  @override
  String get confirmAction => "OK";
  @override
  String get closeAction => "Fermer";
  @override
  String get saveAction => "Enregistrer";
  @override
  String get retryAction => "Réessayer";
  @override
  String get brandSubtitle => "Atelier IA";

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => "Changer d'hôte";
  @override
  String get addHostPairAction => "Ajouter un hôte (appairer)";

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel =>
      "Illustration de l'espace de travail DshAPP";
  @override
  String get readyToStartTitle => "Prêt à commencer?";
  @override
  String get emptyConversationGuide =>
      "Choisissez une session ou créez-en une depuis la barre latérale.\n"
      "Décrivez un objectif, collez du code ou utilisez une commande /.";
  @override
  String get hintPillCode => "Collaboration sur le code";
  @override
  String get hintPillIdeas => "Organiser ses idées";
  @override
  String get hintPillTasks => "Exécuter des tâches";
  @override
  String get emptyConversationFooter =>
      "Sélectionnez ou créez une session pour discuter";
  @override
  String get noMatchingSessions => "Aucune session correspondante";
  @override
  String get tryAnotherKeyword => "Essayez d'autres mots-clés";
  @override
  String get noSessionsYet => "Aucune session pour le moment";
  @override
  String get startWithPlusHint =>
      "Touchez + à côté d'un espace de travail pour démarrer une conversation";

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => "Sans groupe";
  @override
  String get switchWorkspaceTitle => "Changer d'espace de travail";
  @override
  String get workModeSheetTitle => "Mode de travail";
  @override
  String get switchingNow => "Bascule en cours";
  @override
  String get noWorkModesAvailable =>
      "Cet hôte ne propose aucun mode de travail";
  @override
  String get defaultLabel => "Par défaut";
  @override
  String get standardModeLabel => "Standard";
  @override
  String get modelCommandDescription => "Changer le modèle pour cette session";
  @override
  String presetCatalogLoadFailed(String detail) =>
      "Échec du chargement du catalogue de presets: $detail";
  @override
  String workModeSwitchFailed(Object error) => "Échec de la bascule: $error";
  @override
  String accessSwitchFailed(Object error) => "Échec de la bascule: $error";
  @override
  String get accessModeSheetTitle => "Mode d'accès";
  @override
  String get permissionReadOnly => "Lecture seule";
  @override
  String get permissionWorkspaceWrite => "Écriture de l'espace de travail";
  @override
  String get permissionFullAccess => "Accès complet";
  @override
  String get confirmFullAccessTitle => "Activer l'accès complet?";
  @override
  String get fullAccessWarningBody =>
      "« Accès complet » (danger-full-access) accorde aux outils des droits "
      "sans restriction sur le système de fichiers et l'exécution de commandes.";
  @override
  String get riskAcceptContinue => "Je comprends le risque, continuer";

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => "Nouvel objectif";
  @override
  String get editGoalTitle => "Modifier l'objectif";
  @override
  String get objectiveHint => "Description de l'objectif";
  @override
  String goalOperationFailed(Object error) =>
      "Échec de l'action sur l'objectif: $error";
  @override
  String get trajectoryTooltip => "Trajectoire";
  @override
  String get dismissErrorTooltip => "Masquer l'erreur";
  @override
  String commandDirectoryNotReady(String name) =>
      "Catalogue de commandes pas encore prêt; /$name ne peut pas encore être résolu, réessayez dans un instant";
  @override
  String commandExecuteFailed(Object error) => "Échec de la commande: $error";

  // ── composer ──
  @override
  String get composerPlaceholder => "Écrire un message";
  @override
  String sendFailedFallback(Object error) => "Échec de l'envoi: $error";
  @override
  String get commandsTooltip => "Commandes";
  @override
  String get addImageTooltip => "Ajouter des images";
  @override
  String get modelChipPlaceholder => "Modèle";
  @override
  String get sendLabel => "Envoyer";
  @override
  String get stopLabel => "Arrêter";

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => "Aller en bas";
  @override
  String get loadEarlierLabel => "Charger les plus anciens";
  @override
  String get loadingEarlierLabel => "Chargement…";

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => "Injecté";
  @override
  String get copyMessageTooltip => "Copier le message";
  @override
  String get generatingBadge => "Génère";
  @override
  String get copiedTooltip => "Copié";
  @override
  String get copyFullTextTooltip => "Copier tout le texte";
  @override
  String get forkFromHereTooltip =>
      "Dupliquer une nouvelle session à partir d'ici";

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => "Processus de réflexion";
  @override
  String get thinkingEllipsis => "Réfléchit…";
  @override
  String get thinkingBadge => "Réfléchit";
  @override
  String thinkTruncatedSuffix(int total) =>
      "…(tronqué; $total caractères au total)";
  @override
  String get thinkFullTextTitle => "Texte de réflexion complet";
  @override
  String get viewFullThinkingLabel => "Afficher toute la réflexion";

  // ── carte de groupe de processus & contrôle de tour (affichage des étapes) ──
  @override
  String get processKindThinking => 'Réflexion';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      count <= 1 ? '$count étape' : '$count étapes';

  @override
  String turnCompletedTook(String duration) => 'Terminé en $duration';

  @override
  String get turnCompletedLabel => 'Terminé';

  @override
  String get turnStoppedLabel => 'Arrêté';

  @override
  String get turnFailedLabel => 'Échec';

  @override
  String turnDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;
    final parts = <String>[
      if (h > 0) '$h h',
      if (seconds >= 60) '$m min',
      '$s s',
    ];
    return parts.join(' ');
  }

  // ── 工具卡 ──
  @override
  String toolErrorLine(Object error) => "Erreur: $error";
  @override
  String get toolInputLabel => "Entrée";
  @override
  String get toolOutputLabel => "Sortie";
  @override
  String get clipboardCopiedToast => "Copié dans le presse-papiers";
  @override
  String get copyButtonLabel => "Copier";
  @override
  String get viewFullscreenButtonLabel => "Voir en plein écran";
  @override
  String get copyAllTooltip => "Tout copier";
  @override
  String get fullscreenCloseTooltip => "Fermer";
  @override
  String toolHeaderLine(String toolName) => "Outil: $toolName";
  @override
  String callIdLine(String callId) => "ID d'appel: $callId";
  @override
  String toolInputBlock(String input) => "\nEntrée:\n$input";
  @override
  String toolOutputBlock(String output) => "\nSortie:\n$output";
  @override
  String toolErrorBlock(String error) => "\nErreur:\n$error";
  @override
  String displayTruncatedSuffix(int total) =>
      "…(tronqué; $total caractères au total — affichez en plein écran pour la suite)";
  @override
  String get statusRunning => "En cours";
  @override
  String get statusSuccess => "Succès";
  @override
  String get statusFailed => "Échec";
  @override
  String get statusInterrupted => "Interrompu";
  @override
  String get toolNameTerminal => "Commande terminal";
  @override
  String get toolNameReadFile => "Lire un fichier";
  @override
  String get toolNameWriteFile => "Écrire un fichier";
  @override
  String get toolNameEditFile => "Modifier un fichier";
  @override
  String get toolNameFindFiles => "Trouver des fichiers";
  @override
  String get toolNameSearchContent => "Rechercher du contenu";
  @override
  String get toolNameUpdateTodos => "Mettre à jour la liste de tâches";
  @override
  String get toolNameWebSearch => "Recherche web";
  @override
  String get toolNameRunCode => "Exécuter du code";
  @override
  String get toolNameAskUser => "Vous poser une question";
  @override
  String get toolNameManageGoals => "Gestion des objectifs";
  @override
  String get toolNameInvokeSkill => "Appel de skill";
  @override
  String get toolNameWorkflowCard => "Workflow";
  @override
  String get toolNameSubagent => "Sous-agent";
  @override
  String get codeCopyTooltip => "Copier le code";

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      "Plan terminé ($total ${total == 1 ? 'élément' : 'éléments'})";
  @override
  String todoProgress(int total, int done) =>
      "Plan: $total éléments · terminés: $done";

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => "Compactage démarré";
  @override
  String get compactionEndLabel => "Compactage terminé";
  @override
  String get compactionSummaryLabel => "Résumé de compactage";
  @override
  String get compactionPruneLabel => "Élagage par compactage";
  @override
  String get compactionGenericLabel => "Compactage";
  @override
  String compactionMessagesDetail(int count) =>
      "$count ${count == 1 ? 'message compacté' : 'messages compactés'}";

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      "(tentative $attempt/$maxRetries)";
  @override
  String retryAttemptSingle(int attempt) => "(tentative $attempt)";
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? "Réessai" : "Réessai $attemptSuffix";

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => "Rappel de contexte";
  @override
  String get contextInjectLabel => "Injection de contexte";

  // ── 命令卡 ──
  @override
  String get commandCardTitle => "Commande";
  @override
  String get commandRunningStatus => "Exécution…";

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => "Terminé";
  @override
  String get workflowCancelledStatus => "Annulé";
  @override
  String get workflowInterruptedStatus => "Interrompu";
  @override
  String get workflowMemberDone => "Fait";
  @override
  String get workflowMemberCancelled => "Annulé";
  @override
  String workflowTitled(String name) => "Workflow · $name";
  @override
  String get workflowDefaultPhase => "Phase par défaut";
  @override
  String workflowPhaseHeader(String phase) => "Phase $phase";
  @override
  String unknownEventLine(String type) => "Événement inconnu: $type";

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => "Échec du chargement des commentaires";
  @override
  String noteTooLarge(int limit) =>
      "Note trop longue (limite: $limit caractères, note-too-large)";
  @override
  String get ratingFailed => "Échec de l'évaluation";
  @override
  String get ratingWithdrawFailed => "Échec du retrait de l'évaluation";
  @override
  String get rateBeforeNoteError =>
      "Choisissez 👍/👎 avant d'enregistrer une note";
  @override
  String get helpfulTooltip => "Utile";
  @override
  String get notHelpfulTooltip => "Pas utile";
  @override
  String get noteTooltip => "Note";
  @override
  String get feedbackNoteSheetTitle => "Note de commentaires du message";
  @override
  String get currentRatingPositive => "Évaluation actuelle: 👍 Utile";
  @override
  String get currentRatingNegative => "Évaluation actuelle: 👎 Pas utile";
  @override
  String get noteFieldHint => "Note complémentaire (facultatif)";

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => "En cours";
  @override
  String get goalPhasePaused => "En pause";
  @override
  String get goalPhaseBlocked => "Bloqué";
  @override
  String get goalPhaseComplete => "Terminé";
  @override
  String get goalPanelTitle => "Objectif";
  @override
  String goalRoundsStarted(int rounds) =>
      rounds == 1 ? "1 tour lancé" : "$rounds tours lancés";
  @override
  String get goalEditChip => "Modifier";
  @override
  String get goalPauseChip => "Pause";
  @override
  String get goalResumeChip => "Reprendre";
  @override
  String get goalCompleteChip => "Terminer";
  @override
  String get skillSheetHeader =>
      "Skills (/name est envoyé comme un prompt ordinaire)";
  @override
  String skillCatalogLoadFailed(Object error) => "Échec du chargement: $error";

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => "Voir l'image en grand";
  @override
  String viewImageSemantics(int index) => "Voir l'image $index";
  @override
  String get closePreviewSemantics => "Fermer";
  @override
  String get imageRetryTapSemantics =>
      "Échec du chargement de l'image; touchez pour réessayer";
  @override
  String get retryLoadTooltip => "Réessayer le chargement";

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => "État de la session: inactive";
  @override
  String get sessionDotRunning => "État de la session: en cours";
  @override
  String get sessionDotUnread => "État de la session: messages non lus";
  @override
  String get sessionDotNeedsInput => "État de la session: attend une saisie";
  @override
  String get sessionDotError => "État de la session: erreur";

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      "Échec du chargement de l'image; touchez pour réessayer";
  @override
  String get imageAltPlaceholder => "[Image]";

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage =>
      "Ce type de lien ne peut pas être ouvert";
  @override
  String get linkCopiedFallback =>
      "Impossible d'ouvrir le lien; adresse copiée";

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) =>
      'Échec du chargement du fichier : $error';
  @override
  String get fileEmptyLabel => 'Fichier vide';
  @override
  String get fileCopyTooltip => 'Tout copier';
  @override
  String get fileCopiedToast => 'Contenu du fichier copié';
  @override
  String get fileReloadTooltip => 'Recharger';
  @override
  String get fileLoadEarlier => 'Charger les plus anciens';
  @override
  String get fileLoadMore => 'Charger plus';
  @override
  String get fileEofLabel => 'Fin du fichier';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      "Impossible d'ouvrir le sélecteur d'images: $error";

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => "Aperçu de l'image";

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) =>
      more == 1 ? "+ 1 fichier" : "+ $more fichiers";
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Échec de l’opération : $error';

  @override
  String loadOlderFailed(Object error) =>
      'Échec du chargement des messages antérieurs : $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Sélectionner des messages';
  @override
  String selectedCount(int count) =>
      count == 1 ? '1 sélectionné' : '$count sélectionnés';
  @override
  String get copySelectedTooltip => 'Copier la sélection';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? '1 message copié' : '$count messages copiés';
  @override
  String get copySelectedEmpty => 'Aucun contenu à copier';
  @override
  String get cancelSelectionTooltip => 'Quitter la sélection';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Plus d’actions';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Contexte utilisé à $percent%';
  @override
  String get contextDetailTitle => 'Occupation du contexte';
  @override
  String get contextSystemLabel => 'Prompt système';
  @override
  String get contextToolsLabel => 'Outils';
  @override
  String get contextMessagesLabel => 'Messages';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Hôte hors ligne (en veille ou dsh web arrêté), nouvelle tentative";

  @override
  String get connectionNetworkUnreachableNotice => "Impossible de joindre la passerelle ; vérifiez votre réseau";

  @override
  String get connectionDirectUnreachableNotice => "Délai dépassé en connexion directe LAN ; vérifiez le Wi-Fi ou Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Le plugin dsh-mobile manque dans le DSH local ; installez-le pour vous connecter";

  @override
  String get copyCommandAction => "Copier la commande";

  @override
  String exportSucceeded(String path) => 'Exporté vers $path';

  @override
  String get copyPathAction => 'Copier le chemin';

  @override
  String get pendingSendQueued => 'En attente (envoi à la reconnexion)';

  @override
  String get cancelPendingSend => 'Annuler';
}
