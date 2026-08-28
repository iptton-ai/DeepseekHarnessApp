import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间 fr 语言实现(错误码括号保留,便于对照协议排查)。
class ConnectionFr implements ConnectionL10n {
  const ConnectionFr();

  @override
  String get cordisAwaitingApproval => "En attente d'approbation";

  @override
  String get cordisStarting => "Démarrage";

  @override
  String get cordisRunning => "En cours";

  @override
  String get cordisClientPending => "En attente du client web";

  @override
  String get cordisStopped => "Arrêté";

  @override
  String get cordisFailed => "Échec";

  @override
  String get approvalNotPending =>
      "Cette demande d'approbation n'est plus en attente";

  @override
  String get approvalAlreadyResolved =>
      "Cette demande d'approbation a déjà été traitée";

  @override
  String get pluginMissingFromInventory =>
      "Le plugin n'est pas dans l'inventaire (peut-être supprimé)";

  @override
  String get pluginNoRunnableVersion =>
      "Ce plugin n'a aucune version exécutable";

  @override
  String get malformedActionResponse => "Format de réponse inattendu";

  @override
  String get noRunningInstance => "Aucune instance en cours";

  @override
  String actionFailedReason(String reason) => "Échec ($reason)";

  @override
  String get actionFailedFallback => "Échec de l'action";

  @override
  String get actionTimedOut => "Délai de l'action dépassé";

  @override
  String get fetchTimedOut => "Délai de récupération dépassé";

  @override
  String transportFailed(String detail) => "Échec du transport: $detail";

  @override
  String get presetStandardName => "Mode standard";

  @override
  String get presetStandardDescription =>
      "Agent de développement complet: édition de fichiers, shell, recherche "
          "dans les fichiers et sur le web, skills, planification, objectifs, "
          "sous-agents et workflows.";

  @override
  String get presetCodeName => "Mode PTC";

  @override
  String get presetCodeDescription =>
      "Toutes les capacités du mode standard, avec des outils exposés via le "
          "Code Mode SDK pour que le modèle combine des opérations multi-étapes "
          "dans un seul programme TypeScript.";

  @override
  String get presetMinimalName => "Mode minimal";

  @override
  String get presetMinimalDescription =>
      "Agent de développement à deux outils seulement: bash persistant et "
          "str_replace_editor.";

  @override
  String get presetCordisName => "Mode Créateur";

  @override
  String get presetCordisDescription =>
      "Conçu pour créer des presets d'agent personnalisés, avec toutes les "
          "capacités du mode standard plus l'inspection du runtime, les "
          "expérimentations de plugins et des conseils de rédaction de presets.";

  @override
  String get presetErrInvalid =>
      "Impossible de charger ce mode sur l'hôte (agent-preset-invalid)";

  @override
  String get presetErrLocked =>
      "Session déjà démarrée; le mode de travail est verrouillé "
          "(agent-preset-locked)";

  @override
  String get presetErrNotFound =>
      "Ce mode n'existe pas; le catalogue a peut-être changé "
          "(agent-preset-not-found)";

  @override
  String get presetErrConflict =>
      "La session est liée à un autre mode de travail (agent-preset-conflict)";

  @override
  String get presetErrReadOnly =>
      "Ce mode ne prend pas en charge cette opération (agent-preset-read-only)";

  @override
  String get presetErrBusy =>
      "La session est occupée; réessayez dans un instant (agent-busy)";

  @override
  String get presetErrSessionNotFound =>
      "Session introuvable ou supprimée (session-not-found)";

  @override
  String get presetSwitchFailedFallback => "Échec de la bascule";

  @override
  String presetSwitchFailedCode(String code) => "Échec de la bascule ($code)";

  @override
  String get presetStaleMountHint =>
      "Le fichier de composition de ce mode a changé pendant que l'hôte "
          "tournait (souvent après une mise à jour de dsh sans redémarrage); les "
          "anciennes et nouvelles versions entrent en conflit et réessayer ne "
          "sert à rien — redémarrez l'hôte dsh pour rétablir la situation";

  @override
  String hostUnreachable(String reason) => "Hôte inaccessible: $reason";

  @override
  String get dirListTimeout => "Délai dépassé lors du chargement du dossier";

  @override
  String get dirListFailedFallback => "Échec du chargement du dossier";

  @override
  String get dirUnreadableFallback =>
      "Ce dossier est illisible (pas d'autorisation, ou ce n'est pas un répertoire)";

  @override
  String get pickerModeBrowse =>
      "L'hôte utilise son sélecteur natif; la navigation distante dans les "
          "dossiers est indisponible";

  @override
  String get pathInvalidFallback => "Chemin invalide";

  @override
  String dirListFailedAt(String path, String base) =>
      "Impossible de lire « $path »: $base";

  @override
  String get dirExistsFallback =>
      "Un dossier portant ce nom existe déjà";

  @override
  String get dirCreateFailedFallback => "Échec de la création du dossier";

  @override
  String get pickerModeOperate =>
      "L'hôte utilise son sélecteur natif; les opérations distantes sur les "
          "dossiers sont indisponibles";

  @override
  String get folderNameInvalidFallback => "Nom de dossier invalide";

  @override
  String subagentDiagnosticTitle(String reason) => "Diagnostic ($reason)";

  @override
  String get subagentNotFound =>
      "Ce sous-agent n'existe pas ou a expiré";

  @override
  String get subagentParentUnavailable =>
      "Session parent indisponible; impossible d'agir sur ce sous-agent";

  @override
  String get subagentNotResumable =>
      "Ce sous-agent ne peut pas être repris (ponctuel ou déjà terminé)";

  @override
  String get subagentUnauthorized => "Pas d'accès à ce sous-agent";

  @override
  String get subagentDeliveryUnavailable =>
      "La remise des messages au sous-agent est temporairement indisponible; "
          "réessayez dans un instant";

  @override
  String get subagentCatalogDiagnostic =>
      "Le catalogue des sous-agents présente des problèmes de diagnostic; "
          "certaines lignes sont inutilisables";

  @override
  String opFailedTyped(String type) => "Échec de l'opération ($type)";

  @override
  String requestTimeoutDetail(String detail) =>
      "Délai de la requête dépassé: $detail";

  @override
  String opFailedDetail(String detail) => "Échec de l'opération: $detail";

  @override
  String unreachable(String authority, String detail) =>
      "Connexion à $authority impossible: $detail";

  @override
  String connectionInterrupted(String detail) =>
      "Connexion interrompue: $detail";

  @override
  String tlsHandshakeFailed(String detail) =>
      "Échec de la poignée de main TLS: $detail";

  @override
  String get gatewayResponseNotJson =>
      "La réponse de la passerelle n'est pas du JSON";

  @override
  String get gatewayMissingToken =>
      "Il manque un jeton dans la réponse de la passerelle";

  @override
  String get wrongPassword => "Mot de passe incorrect";

  @override
  String get passwordLoginDisabled =>
      "La connexion par mot de passe est désactivée sur cette passerelle; "
          "utilisez l'appairage";

  @override
  String get tooManyAttempts =>
      "Trop de tentatives; réessayez plus tard";

  @override
  String gatewayHttpError(int status) =>
      "Erreur de passerelle (HTTP $status)";

  @override
  String get gatewayNotJsonObject =>
      "La réponse de la passerelle n'est pas un objet JSON";

  @override
  String get pairCodeConflictRetry =>
      "Collision lors de la génération du code d'appairage; veuillez réessayer";

  @override
  String unknownCommandName(String name) => "Commande inconnue /$name";

  @override
  String commandDirectoryNotReady(String name) =>
      "Catalogue de commandes pas encore prêt; exécution de /$name refusée";

  @override
  String commandExecuteFailed(String detail) =>
      "Échec de l'exécution de la commande: $detail";

  @override
  String get commandExecuteTimeout =>
      "Délai d'exécution de la commande dépassé";

  @override
  String get ratingStale =>
      "Votre évaluation est obsolète; veuillez réessayer";

  @override
  String noteTooLarge(int maxBytes) =>
      "Note trop longue (limite: $maxBytes caractères)";

  @override
  String get feedbackReadTimeout =>
      "Délai dépassé lors de la lecture des commentaires";

  @override
  String get ratingSubmitTimeout =>
      "Délai dépassé lors de l'envoi de l'évaluation";

  @override
  String get ratingWithdrawTimeout =>
      "Délai dépassé lors du retrait de l'évaluation";

  @override
  String imageCountExceeded(int count, int max) =>
      "Trop d'images ($count > $max)";

  @override
  String mediaTypeUnsupported(String mediaType) =>
      "Type de média non pris en charge: $mediaType";

  @override
  String imageTooLarge(int bytes, int max) =>
      "Image trop grande ($bytes > $max octets)";

  @override
  String pixelsExceeded(int pixels, int max) =>
      "Budget de pixels dépassé ($pixels > $max)";

  @override
  String messageImageBytesExceeded(int total, int max) =>
      "Le total des images du message dépasse la limite ($total > $max)";
}
