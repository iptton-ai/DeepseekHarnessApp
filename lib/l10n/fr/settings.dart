import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间 fr 语言实现(协议词 provider/danger-full-access 与
// 命令样例原样保留;简单复数分支,不引 ICU)。
class SettingsFr implements SettingsL10n {
  const SettingsFr();

  @override
  String get language => "Langue";

  @override
  String get settingsTitle => "Paramètres";

  @override
  String get refreshing => "Actualisation…";

  @override
  String get refreshTooltip => "Actualiser";

  @override
  String get sectionSession => "Session";

  @override
  String get sectionConnection => "Connexion";

  @override
  String get sectionAppearance => "Apparence";

  @override
  String get sectionProviders => "Fournisseurs de modèles";

  @override
  String get sectionGeneral => "Général";

  @override
  String get noProviders => "Aucun fournisseur disponible";

  @override
  String reloadFailed(String detail) => "Échec de l'actualisation: $detail";

  @override
  String operationFailed(String detail) => "Échec de l'opération: $detail";

  @override
  String get conflictReloaded =>
      "Configuration modifiée ailleurs; la dernière version a été rechargée";

  @override
  String get pickModel => "Sélection du modèle";

  @override
  String get pickModelSubtitle =>
      "Choisissez le modèle et le niveau de raisonnement pour la session en cours";

  @override
  String get startPairing => "Lancer l'appairage";

  @override
  String get startPairingSubtitle =>
      "Générez un code d'appairage avec un ordinateur exécutant DSH";

  @override
  String get addHost => "Ajouter un hôte (appairer)";

  @override
  String get addHostSubtitle =>
      "Générez un code d'appairage avec un autre ordinateur exécutant DSH";

  @override
  String get deviceNameTitle => "Nom de cet appareil";

  @override
  String deviceNameWithValue(String value) => "Nom de cet appareil · $value";

  @override
  String get deviceNameSubtitle =>
      "Nom d'appareil montré à l'ordinateur pendant l'appairage";

  @override
  String get connected => "Connecté";

  @override
  String connectedWith(String machine) => "Connecté · $machine";

  @override
  String get connectedSessionsAvailable => "Connecté · sessions disponibles";

  @override
  String get disconnected => "Non connecté";

  @override
  String disconnectedWith(String machine) => "$machine · déconnecté";

  @override
  String get reconnectingLost => "Connexion perdue, reconnexion automatique";

  @override
  String get dshOnline => "Service DSH en ligne, sessions disponibles";

  @override
  String get tapToSwitchHost => "Touchez pour basculer vers cet hôte";

  @override
  String get reconnect => "Reconnecter";

  @override
  String get removeHost => "Supprimer l'hôte";

  @override
  String removeHostActiveBody(String name) =>
      "Les identifiants d'appairage de « $name » seront supprimés; la connexion "
      "actuelle basculera vers un autre hôte appairé. Cette action est "
      "irréversible.";

  @override
  String removeHostInactiveBody(String name) =>
      "Les identifiants d'appairage de « $name » seront supprimés. Cette action "
      "est irréversible.";

  @override
  String get delete => "Supprimer";

  @override
  String get cancel => "Annuler";

  @override
  String get routableBadge => "Routable";

  @override
  String get notConfigured => "Non configuré";

  @override
  String get customBadge => "Personnalisé";

  @override
  String get defaultPermissionPreset => "Preset d'autorisation par défaut";

  @override
  String permissionUpdatedTo(String preset) =>
      "Autorisation par défaut mise à jour: $preset";

  @override
  String get notSet => "Non défini";

  @override
  String get dangerConfirmTitle => "Confirmation du risque: accès complet";

  @override
  String get dangerConfirmBody =>
      "« Accès complet » (danger-full-access) accorde aux outils des droits sans "
      "restriction sur le système de fichiers et l'exécution de commandes, ce "
      "qui affecte toutes les sessions créées ensuite. Confirmez que vous "
      "comprennez et acceptez ce risque.";

  @override
  String get dangerConfirmAccept => "Je comprends le risque, continuer";

  @override
  String get apiKeyRequired => "Saisissez une clé API";

  @override
  String get credentialRefMissing =>
      "Ce fournisseur n'a pas de référence d'identifiants associée; la clé ne "
      "peut pas être écrite";

  @override
  String get keySaved => "Clé enregistrée";

  @override
  String get invalidBaseUrl => "Saisissez une adresse HTTP ou HTTPS valide";

  @override
  String get baseUrlSaved => "URL de base enregistrée";

  @override
  String get modelsUpdated => "Liste de modèles mise à jour";

  @override
  String get deleteProvider => "Supprimer le fournisseur";

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ", et sa référence d'identifiants $credentialRef sera également effacée"
        : "";
    return "La configuration de « $name » sera supprimée$refNote. Cette action "
        "est irréversible.";
  }

  @override
  String get deleted => "Supprimé";

  @override
  String get apiKeyLabel => "Clé API";

  @override
  String get configuredBadge => "Configuré";

  @override
  String get apiKeyHint =>
      "Saisissez une clé pour remplacer (écriture seule, jamais affichée en clair)";

  @override
  String get showKeyTooltip => "Afficher la clé";

  @override
  String get hideKeyTooltip => "Masquer la clé";

  @override
  String get saving => "Enregistrement…";

  @override
  String get saveKey => "Enregistrer la clé";

  @override
  String get baseUrlLabel => "URL de base";

  @override
  String get saveBaseUrl => "Enregistrer l'URL de base";

  @override
  String get modelsLabel => "Modèles";

  @override
  String get noModels => "Aucun modèle pour le moment";

  @override
  String get discovering => "Récupération…";

  @override
  String get discoverModelsAction => "Récupérer les modèles disponibles";

  @override
  String discoverFailed(String detail) => "Échec de la récupération: $detail";

  @override
  String get discoveredEmpty =>
      "Requête réussie, mais aucun modèle utilisable n'a été trouvé";

  @override
  String get availableModelsLabel =>
      "Modèles disponibles (cochez, puis appliquez)";

  @override
  String get applying => "Application…";

  @override
  String get applySelectedModels => "Appliquer les modèles sélectionnés";

  @override
  String get deleting => "Suppression…";

  @override
  String get providerKeyConfigured => "Clé configurée";

  @override
  String get credentialsMissing => "Identifiants manquants";

  @override
  String get credentialsNoRef => "Pas de référence d'identifiants";

  @override
  String get semanticCredentialsConfigured => "Identifiants configurés";

  @override
  String get semanticCredentialsNone => "Aucun identifiant configuré";

  @override
  String get readOnlyNotice =>
      "La configuration actuelle est en lecture seule; vous pouvez la consulter, "
      "mais pas enregistrer ni supprimer.";

  @override
  String get privilegeNote =>
      "Les fournisseurs de modèles et la configuration générale ne sont "
      "disponibles qu'en mode bureau local (loopback) ou distant authentifié";

  @override
  String get retry => "Réessayer";

  @override
  String get connectHostTitle => "Se connecter à un hôte DSH";

  @override
  String get connectLanHelper =>
      "Les hôtes LAN exigent dsh web --host <IP> --trusted-host <authority>";

  @override
  String get connectAction => "Se connecter";

  @override
  String get privilegeHiddenNote =>
      "Cette fonction n'est disponible qu'en connexion bureau locale (loopback)";

  @override
  String loadFailed(String error) => "Échec du chargement: $error";

  @override
  String get unroutableWarning =>
      "Le provider actuel n'est pas routable: les envois renverront "
      "model-unavailable";

  @override
  String get reasoningEffortLabel => "Niveau de raisonnement";

  @override
  String get selectModel => "Choisir un modèle";

  @override
  String get apply => "Appliquer";

  @override
  String get deviceNameInvalid =>
      "Le nom ne peut être vide ni « localhost » (1-32 caractères)";

  @override
  String get deviceNameFieldLabel => "Nom de l'appareil";

  @override
  String get deviceNameHint => "ex. iPhone-Bureau ou Android-Pixel8";

  @override
  String get save => "Enregistrer";

  @override
  String get themeSaveFailedRestored =>
      "Échec de l'enregistrement du thème; votre choix précédent a été rétabli";

  @override
  String get themeLight => "Clair";

  @override
  String get themeDark => "Sombre";

  @override
  String get themeSystem => "Système";

  @override
  String themeSegmentSemantics(String label) => "Thème $label";

  @override
  String get welcomeEyebrow => "Votre atelier IA";

  @override
  String get welcomeTitle => "Bienvenue dans DshAPP";

  @override
  String get welcomeBody =>
      "DshAPP est le client Flutter de l'interface de bureau dsh, en formes "
      "bureau et mobile. Le bureau offre toutes les fonctions d'espace de "
      "travail et de paramétrage; le mobile est optimisé pour le tactile avec "
      "les actions courantes à portée de doigt — les deux partagent les mêmes "
      "sessions et la même configuration.";

  @override
  List<String> get welcomeTags => const [
    "Bureau + mobile",
    "Sessions synchronisées",
    "Optimisé tactile",
  ];

  @override
  String get connectStepEyebrow => "Des connexions claires et maîtrisées";

  @override
  String get connectStepTitle => "Modes de connexion";

  @override
  String get connectStepBody =>
      "Les connexions locales (loopback) ou distantes authentifiées débloquent "
      "tous les paramètres ainsi que la configuration des identifiants et des "
      "modèles. Les connexions LAN non authentifiées conservent les fonctions "
      "essentielles: discussion, approbation et file d'attente; les panneaux "
      "privilégiés se masquent automatiquement. Assurez-vous de faire confiance "
      "à l'hôte avant de vous connecter.";

  @override
  List<String> get connectStepTags => const [
    "Loopback · Toutes les fonctions",
    "Distant authentifié · Toutes les fonctions",
    "LAN · Fonctions essentielles",
  ];

  @override
  String get readyEyebrow => "Tout est prêt";

  @override
  String get readyTitle => "Commencer";

  @override
  String get readyBody =>
      "Créez ou choisissez une session pour discuter; changez d'espace de travail "
      "depuis la barre latérale, et retrouvez les Paramètres en bas de la barre "
      "latérale pour ajuster apparence, connexion et modèles. Bonne prise en main!";

  @override
  List<String> get readyTags => const [
    "Choisir une session",
    "Changer d'espace de travail",
    "Ajuster à tout moment",
  ];

  @override
  String get onboardingBack => "Retour";

  @override
  String get onboardingNext => "Suivant";

  @override
  String get onboardingFinish => "Terminé";

  @override
  String get attentionTitle => "Nécessite votre attention";

  @override
  String get attentionEmpty => "Rien en attente";

  @override
  String get attendLater => "Plus tard";

  @override
  String get awaitingApprovalAndAnswer =>
      "Attend une approbation et une réponse";

  @override
  String get awaitingApproval => "Attend une approbation";

  @override
  String get awaitingAnswer => "Attend une réponse";

  @override
  String get todoPanelTitle => "Tâches";

  @override
  String todoDone(int n) => "$n terminées";

  @override
  String todoInProgress(int n) => "$n en cours";

  @override
  String todoPending(int n) => "$n en attente";

  @override
  String get todoSummaryEmpty => "0 élément";

  @override
  String statsTurnsSteps(int turns, int steps) =>
      "${_count(turns, 'tour', 'tours')} · ${_count(steps, 'étape', 'étapes')}";

  @override
  String statsLlmDuration(String duration) => "LLM $duration";

  @override
  String statsToolDuration(String duration) => "Outils $duration";

  @override
  String statsTtftMean(String duration) => "TTFT moy. $duration";

  @override
  String statsCacheHit(int percent) => "Succès de cache $percent%";

  @override
  String statsTokensIO(String input, String output) =>
      "Entrée $input · Sortie $output";

  @override
  String get chooseDirectory => "Choisir un dossier";

  @override
  String get closeTooltip => "Fermer";

  @override
  String get homeCrumb => "Accueil";

  @override
  String get showHiddenEntries => "Afficher les éléments masqués";

  @override
  String get folderNameHint => "Nom du nouveau dossier";

  @override
  String get createFolder => "Créer";

  @override
  String get chooseThisDirectory => "Choisir ce dossier";

  @override
  String get directoryEmpty => "Ce dossier est vide";

  /// `1 tour` / `3 tours` — pluriel simple.
  static String _count(int n, String singular, String plural) =>
      n == 1 ? '$n $singular' : '$n $plural';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Inclure la réflexion et les outils';
  @override
  String get selectAuxiliarySubtitle =>
      'Une fois activé, la sélection peut inclure le processus de réflexion et le texte des appels d’outils';

  // ---- affichage des étapes de travail ----
  @override
  String get transcriptViewTitle => 'Détails du travail';

  @override
  String get transcriptViewSubtitle =>
      "Choisissez le niveau de détail affiché pour les appels d'outils";

  @override
  String get transcriptModeCompact => 'Compact';

  @override
  String get transcriptModeStandard => 'Standard';

  @override
  String get transcriptModeDetailed => 'Détaillé';

  @override
  String get transcriptModeVerbose => 'Tout déplier';
}
