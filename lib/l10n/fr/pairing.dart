import 'package:singleman/l10n/sections/pairing.dart';

// pairing 命名空间 fr 语言实现(合规话术按原意完整译出,不软化)。
class PairingFr implements PairingL10n {
  const PairingFr();

  @override
  String get title => "Appairage";

  @override
  String get heroSemantics =>
      "Illustration d'un téléphone se connectant en toute sécurité à un ordinateur";

  @override
  String get chooseMethodHint =>
      "Connectez-vous à un ordinateur exécutant DSH — choisissez l'une des deux méthodes";

  @override
  String get scanPairRecommended => "Scanner le QR pour appairer (recommandé)";

  @override
  String get pasteInviteRecommended =>
      "Coller l'invitation pour appairer (recommandé)";

  @override
  String get scanInviteHint =>
      "Scannez le QR code dans la fenêtre « Accès mobile » du Mac — "
      "l'adresse de la passerelle accompagne le code; l'adresse saisie "
      "ci-dessous n'est pas utilisée";

  @override
  String get pasteInviteHint =>
      "Collez le lien d'invitation copié depuis la fenêtre « Accès mobile » "
      "du Mac — l'adresse de la passerelle accompagne l'invitation; "
      "l'adresse saisie ci-dessous n'est pas utilisée";

  @override
  String get orManualPairing => "Ou appairer manuellement";

  @override
  String detectedInviteHint(String target) => 'Invitation détectée · $target';

  @override
  String get detectedInviteAction => 'Connecter';

  @override
  String get gatewayLabel => "Adresse de la passerelle (appairage manuel)";

  @override
  String get gatewayHelper =>
      "Saisissez l'adresse de la passerelle → générez un code d'appairage → "
      "tapez-le dans la fenêtre « Accès mobile » du Mac; un simple code à "
      "10 chiffres permet aussi d'appairer contre cette adresse";

  @override
  String deviceNameLabel(String name) => "Cet appareil · $name";

  @override
  String get localDeviceName => "Cet appareil";

  @override
  String get namePlaceholder => "…";

  @override
  String invalidInvite(String origin) =>
      "$origin ne contient pas d'invitation d'appairage valide"
      "(scannez le QR code de « Accès mobile » de dsh web; ou scannez avec "
      "l'appareil photo du système, touchez « Copier » sur la page de "
      "réception, puis collez ici)";

  @override
  String get scanOrigin => "Contenu scanné";

  @override
  String get clipboardOrigin => "Contenu du presse-papiers";

  @override
  String get directConnectTitle => "Direct";

  @override
  String directConnectHint(String label) =>
      'Connexion directe à $label (même LAN / Tailscale, sans passerelle de relais)';

  @override
  String get directConnectAction => "Connexion directe";

  @override
  String directConnectFailed(String detail) =>
      'Échec de la connexion directe : $detail';

  @override
  String get badAddressFormat =>
      "Format d'adresse invalide — seuls http:// ou https:// sont pris en charge";

  @override
  String pairStartFailed(String detail) =>
      "Échec du démarrage de l'appairage: $detail";

  @override
  String pollFailed(String message) => "Échec de la scrutation: $message";

  @override
  String get codeAlreadyUsed =>
      "Ce code d'appairage a déjà été utilisé. Veuillez recommencer";

  @override
  String tokenExpiredNotice(String date) =>
      'Votre jeton d’appairage a expiré le $date. Veuillez réappairer en scannant le code QR';

  @override
  String get tokenRejectedNotice =>
      'Cet appairage n\u2019est plus valide (jeton rejeté par la passerelle). Veuillez réappairer';

  @override
  String get codeExpired =>
      "Ce code d'appairage a expiré. Veuillez recommencer";

  @override
  String confirmFailed(String detail) =>
      "Échec de la confirmation de l'appairage: $detail";

  @override
  String selfCode(String code) => "Votre code $code";

  @override
  String get waitingNoInvite =>
      "Tapez ce code dans « Accès mobile » de dsh web sur votre Mac (ou dans "
      "le terminal pair.sh):";

  @override
  String waitingWithInvite(String label, String authority) =>
      "L'invitation scannée provenant de $label est prête (passerelle "
      "$authority); le Mac acceptera automatiquement:";

  @override
  String get codeValidDuration => "Valable 10 minutes";

  @override
  String get waitingForHost => "En attente de l'acceptation par l'ordinateur…";

  @override
  String get cancelAction => "Annuler";

  @override
  String get pickMatchingHostCode =>
      "Choisissez le code d'hôte qui correspond à celui affiché dans votre terminal Mac";

  @override
  String anchoredHostCode(String formatted) =>
      "Le Mac auquel vous vous connectez doit afficher le code d'hôte $formatted";

  @override
  String inviteOfferHint(String label) =>
      "De $label — la carte verte est le Mac que vous avez scanné";

  @override
  String get verifyMatchGuidance =>
      "Les codes correspondent à ce qu'affiche votre Mac cible → touchez "
      "l'icône ✓ de cette carte pour confirmer";

  @override
  String get verifyMismatchWarning =>
      "Un code non correspondant est apparu → connexion potentiellement "
      "malveillante: votre serveur passerelle pourrait être compromis. Ne le "
      "sélectionnez pas";

  @override
  String get scanMatchedBadge => "Correspondance du scan";

  @override
  String offerSubtitle(String hostLabel, int port) =>
      "$hostLabel · Tunnel $port";

  @override
  String get defaultHostName => "Mac";

  @override
  String get confirming => "Confirmation de l'appairage…";

  @override
  String get switchPairedHost => "Basculer vers un hôte appairé";

  @override
  String get tapToSwitchHost => "Touchez pour basculer vers cet hôte";

  @override
  String get generatePairingCode => "Générer un code d'appairage";

  // ── 扫码页(qr_scan_page)──

  @override
  String get qrScanTitle => "Scanner pour appairer";

  @override
  String get aimAtQrHint =>
      "Visez le QR code de « Accès mobile » de dsh web sur votre Mac";

  @override
  String get torchOffTooltip => "Éteindre la lampe torche";

  @override
  String get torchOnTooltip => "Allumer la lampe torche";

  @override
  String get pasteFromClipboard => "Coller depuis le presse-papiers";

  @override
  String get cameraDeniedMessage =>
      "Autorisation de l'appareil photo refusée.\nAccordez l'accès à "
      "l'appareil photo pour DshAPP dans les réglages système, puis "
      "réessayez, ou scannez avec l'appareil photo du système, touchez "
      "« Copier » sur la page de réception, puis collez ici.";

  @override
  String cameraUnavailable(String code) =>
      "Appareil photo indisponible ($code).\nVous pouvez réessayer, ou coller "
      "l'invitation depuis le presse-papiers.";

  @override
  String get retryAction => "Réessayer";

  // ── 隐私门(privacy_gate)──

  @override
  String get communityDisclaimer =>
      "Cette application est une version communautaire sans lien direct avec "
      "le projet officiel DeepSeek Harness; elle existe pour rendre pratique "
      "l'accès mobile à DeepSeek Harness sur des hôtes depuis des appareils "
      "HarmonyOS.";

  @override
  List<String> get summaryPoints => const <String>[
    "Un outil de contrôle de terminal pour DeepSeek Harness (dsh), conçu "
        "pour les développeurs",
    "Ne collecte aucune donnée — ni comptes, ni publicité, ni statistiques, "
        "ni pistage",
    "Ne fournit aucun backend ni service LLM; les services proviennent de "
        "l'hôte auquel vous vous connectez",
    "Les connexions réseau ne démarrent qu'après avoir touché « Accepter »; "
        "les cibles sont entièrement configurées par vous",
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection(
      "1. Comment nous collectons et utilisons les informations",
      <String>[
        "DshAPP ne collecte aucune information personnelle: pas de système "
            "de comptes, pas d'identifiants d'appareil, aucun SDK "
            "d'analyse/publicité/pistage, aucun rapport de plantage.",
        "Le contenu de vos sessions transite uniquement entre votre appareil "
            "et l'hôte que vous configurez vous-même; nous n'y participons "
            "pas et ne pouvons pas le voir.",
      ],
    ),
    PolicySection("2. Comment les services sont fournis", <String>[
      "Cette application est un outil de contrôle de terminal pour "
          "l'outil de programmation DeepSeek Harness (dsh); elle ne fournit "
          "elle-même aucun backend ni service LLM.",
      "Tous les services proviennent du backend auquel vous (développeur) "
          "vous connectez et de DeepSeek Harness.",
    ]),
    PolicySection("3. Données locales et stockage", <String>[
      "L'application ne stocke que sur cet appareil: identifiants "
          "d'appairage (jeton d'appareil), nom de l'appareil et préférences "
          "d'interface; la désinstallation efface tout.",
      "Le nom de l'appareil n'est envoyé qu'à votre propre passerelle "
          "pendant l'appairage/la connexion, pour la liste des appareils "
          "appairés côté hôte.",
    ]),
    PolicySection("4. Autorisations système", <String>[
      "Autorisation réseau: se connecte aux hôtes et passerelles que vous "
          "configurez et transporte sessions et commandes de contrôle.",
      "Autorisation appareil photo (mobile Android/iOS/OHOS): uniquement "
          "pour scanner les QR codes d'appairage; aucune photo, aucune "
          "vidéo. La refuser n'affecte pas les autres fonctions — la saisie "
          "manuelle ou l'appairage via le presse-papiers restent possibles. "
          "La version de bureau ne demande jamais l'accès à l'appareil photo.",
    ]),
    PolicySection("5. Vos droits", <String>[
      "Vous pouvez révoquer les autorisations à tout moment dans les "
          "réglages système; la désinstallation supprime toutes les données "
          "locales; si vous n'acceptez pas cette politique, vous pouvez "
          "quitter l'application à tout moment.",
    ]),
    PolicySection("6. Mises à jour de la politique et nous contacter", <String>[
      "En cas de changement substantiel de cette politique, nous vous "
          "redemanderons votre consentement dans l'application.",
      "Pour toute question ou pour exercer vos droits sur vos données, "
          "contactez: iptton@gmail.com",
    ]),
  ];

  @override
  String get declinedDialogTitle => "Refuser et quitter?";

  @override
  String get declinedDialogBody =>
      "DshAPP ne peut pas être utilisé sans accepter la politique de "
      "confidentialité. Si certaines clauses vous posent question, touchez "
      "« Y réfléchir », ou écrivez-nous par e-mail.";

  @override
  String get declineReconsider => "Y réfléchir";

  @override
  String get declineAndExit => "Refuser et quitter";

  @override
  String fullPolicyLine(String url) =>
      "Politique de confidentialité complète: $url";

  @override
  String get declineAction => "Refuser";

  @override
  String get agreeAndContinue => "Accepter et continuer";

  @override
  String get welcomeTitle => "Bienvenue dans DshAPP";

  @override
  String get welcomeSubtitle =>
      "Veuillez lire et accepter la politique de confidentialité avant "
      "d'utiliser l'application";
}
