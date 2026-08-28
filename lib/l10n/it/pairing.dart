import 'package:singleman/l10n/sections/pairing.dart';

// pairing 命名空间 it 语言实现(合规话术按原意完整译出,不软化)。
class PairingIt implements PairingL10n {
  const PairingIt();

  @override
  String get title => "Abbinamento";

  @override
  String get heroSemantics =>
      "Illustrazione di un telefono connesso in sicurezza a un computer";

  @override
  String get chooseMethodHint =>
      "Connettiti a un computer con DSH in esecuzione — scegli uno dei due metodi";

  @override
  String get scanPairRecommended =>
      "Abbina scannerizzando il QR (consigliato)";

  @override
  String get pasteInviteRecommended =>
      "Abbina incollando l'invito (consigliato)";

  @override
  String get scanInviteHint =>
      "Scannerizza il codice QR nella finestra « Accesso mobile » del Mac — "
          "l'indirizzo del gateway arriva con il codice; l'indirizzo inserito "
          "qui sotto non viene usato";

  @override
  String get pasteInviteHint =>
      "Incolla il link d'invito copiato dalla finestra « Accesso mobile » del "
          "Mac — l'indirizzo del gateway arriva con l'invito; l'indirizzo "
          "inserito qui sotto non viene usato";

  @override
  String get orManualPairing => "Oppure abbina manualmente";

  @override
  String get gatewayLabel =>
      "Indirizzo del gateway (abbinamento manuale)";

  @override
  String get gatewayHelper =>
      "Inserisci l'indirizzo del gateway → genera un codice di abbinamento → "
          "digitalo nella finestra « Accesso mobile » del Mac; anche un semplice "
          "codice di 10 cifre avvia l'abbinamento su questo indirizzo";

  @override
  String deviceNameLabel(String name) => "Questo dispositivo · $name";

  @override
  String get localDeviceName => "Questo dispositivo";

  @override
  String get namePlaceholder => "…";

  @override
  String invalidInvite(String origin) =>
      "$origin non contiene un invito di abbinamento valido"
      "(scannerizza il codice QR da « Accesso mobile » di dsh web; oppure usa la "
          "fotocamera di sistema, tocca « Copia » nella pagina di destinazione e "
          "incolla qui)";

  @override
  String get scanOrigin => "Contenuto scannerizzato";

  @override
  String get clipboardOrigin => "Contenuto degli appunti";

  @override
  String get badAddressFormat =>
      "Formato dell'indirizzo non valido — sono supportati solo http:// o https://";

  @override
  String get enterPassword => "Inserisci la password";

  @override
  String pairStartFailed(String detail) =>
      "Avvio dell'abbinamento non riuscito: $detail";

  @override
  String loginFailed(String detail) =>
      "Accesso non riuscito: $detail";

  @override
  String pollFailed(String message) =>
      "Sondaggio non riuscito: $message";

  @override
  String get codeAlreadyUsed =>
      "Questo codice di abbinamento è già stato usato. Ricomincia";

  @override
  String get codeExpired =>
      "Questo codice di abbinamento è scaduto. Ricomincia";

  @override
  String confirmFailed(String detail) =>
      "Conferma dell'abbinamento non riuscita: $detail";

  @override
  String selfCode(String code) => "Il tuo codice $code";

  @override
  String get waitingNoInvite =>
      "Digita questo codice in « Accesso mobile » di dsh web sul Mac (oppure nel "
          "terminale pair.sh):";

  @override
  String waitingWithInvite(String label, String authority) =>
      "L'invito scannerizzato da $label è pronto (gateway $authority); il Mac "
          "accetterà automaticamente:";

  @override
  String get codeValidDuration => "Valido per 10 minuti";

  @override
  String get waitingForHost =>
      "In attesa che il computer accetti…";

  @override
  String get cancelAction => "Annulla";

  @override
  String get pickMatchingHostCode =>
      "Scegli il codice host corrispondente a quello mostrato nel terminale del Mac";

  @override
  String anchoredHostCode(String formatted) =>
      "Il Mac a cui ti stai connettendo dovrebbe mostrare il codice host $formatted";

  @override
  String inviteOfferHint(String label) =>
      "Da $label — la scheda verde è il Mac scannerizzato";

  @override
  String get verifyMatchGuidance =>
      "I codici corrispondono a quelli mostrati sul Mac di destinazione → tocca "
          "l'icona ✓ su quella scheda per confermare";

  @override
  String get verifyMismatchWarning =>
      "È comparso un codice non corrispondente → possibile connessione "
          "dannosa: il tuo server gateway potrebbe essere compromesso. Non "
          "selezionarlo";

  @override
  String get scanMatchedBadge => "Corrispondenza dallo scan";

  @override
  String offerSubtitle(String hostLabel, int port) =>
      "$hostLabel · Tunnel $port";

  @override
  String get defaultHostName => "Mac";

  @override
  String get confirming => "Conferma dell'abbinamento…";

  @override
  String get orPasswordLogin => "Oppure accedi con la password";

  @override
  String get passwordLabel => "Password";

  @override
  String get passwordHelper =>
      "Password d'accesso impostata dall'amministratore del gateway";

  @override
  String get passwordLoginFallback =>
      "Accedi con la password (di riserva)";

  @override
  String get switchPairedHost =>
      "Passa a un host abbinato";

  @override
  String get tapToSwitchHost =>
      "Tocca per passare a questo host";

  @override
  String get generatePairingCode => "Genera codice di abbinamento";

  // ── 扫码页(qr_scan_page)──

  @override
  String get qrScanTitle => "Scannerizza per abbinare";

  @override
  String get aimAtQrHint =>
      "Inquadra il codice QR di « Accesso mobile » di dsh web sul Mac";

  @override
  String get torchOffTooltip => "Spegni la torcia";

  @override
  String get torchOnTooltip => "Accendi la torcia";

  @override
  String get pasteFromClipboard => "Incolla dagli appunti";

  @override
  String get cameraDeniedMessage =>
      "Permesso della fotocamera negato.\nConcedi l'accesso alla fotocamera per "
          "DshAPP nelle impostazioni di sistema e riprova, oppure usa la "
          "fotocamera di sistema, tocca « Copia » nella pagina di destinazione e "
          "incolla qui.";

  @override
  String cameraUnavailable(String code) =>
      "Fotocamera non disponibile ($code).\nPuoi riprovare, oppure incollare "
          "l'invito dagli appunti.";

  @override
  String get retryAction => "Riprova";

  // ── 隐私门(privacy_gate)──

  @override
  String get communityDisclaimer =>
      "Questa app è una versione della community senza alcun legame diretto con "
          "il progetto ufficiale DeepSeek Harness; esiste per rendere comodo "
          "l'accesso mobile a DeepSeek Harness sugli host dai dispositivi "
          "HarmonyOS.";

  @override
  List<String> get summaryPoints => const <String>[
        "Uno strumento di controllo terminale per DeepSeek Harness (dsh), pensato "
            "per i programmatori",
        "Non raccoglie alcun dato — niente account, niente pubblicità, niente "
            "statistiche, niente tracciamento",
        "Non fornisce servizi backend né LLM; i servizi provengono dall'host a cui "
            "ti connetti",
        "Le connessioni di rete partono solo dopo aver toccato « Accetto »; gli "
            "obiettivi di connessione sono configurati interamente da te",
      ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
        PolicySection("1. Come raccogliamo e usiamo le informazioni", <String>[
          "DshAPP non raccoglie alcuna informazione personale: nessun sistema di "
              "account, nessun identificatore del dispositivo, nessun SDK di "
              "analisi/pubblicità/tracciamento, nessuna segnalazione di arresti "
              "anomali.",
          "Il contenuto delle sessioni viaggia soltanto tra il tuo dispositivo e "
              "l'host che configuri tu stesso; noi non partecipiamo e non possiamo "
              "vederlo.",
        ]),
        PolicySection("2. Come vengono forniti i servizi", <String>[
          "Questa app è uno strumento di controllo terminale per lo strumento di "
              "programmazione DeepSeek Harness (dsh); non fornisce di per sé "
              "servizi backend né LLM.",
          "Tutti i servizi provengono dal backend a cui ti connetti (come "
              "sviluppatore) e da DeepSeek Harness.",
        ]),
        PolicySection("3. Dati locali e archiviazione", <String>[
          "L'app salva solo su questo dispositivo: credenziali di abbinamento "
              "(token del dispositivo), nome del dispositivo e preferenze "
              "d'interfaccia; la disinstallazione rimuove tutto.",
          "Il nome del dispositivo viene inviato solo al tuo gateway durante "
              "abbinamento/connessione, per l'elenco dei dispositivi abbinati sul "
              "lato host.",
        ]),
        PolicySection("4. Permessi di sistema", <String>[
          "Permesso di rete: si connette agli host e ai gateway che configuri, "
              "trasportando sessioni e comandi di controllo.",
          "Permesso fotocamera (versione mobile Android/iOS/OHOS): solo per "
              "scannerizzare i codici QR di abbinamento; nessuna foto, nessun "
              "video. Il rifiuto non influisce sulle altre funzioni — restano "
              "possibili l'inserimento manuale o l'abbinamento tramite appunti. "
              "La versione desktop non richiede mai la fotocamera.",
        ]),
        PolicySection("5. I tuoi diritti", <String>[
          "Puoi revocare i permessi in qualsiasi momento nelle impostazioni di "
              "sistema; la disinstallazione elimina tutti i dati locali; se non "
              "accetti questa informativa puoi uscire dall'app in qualsiasi "
              "momento.",
        ]),
        PolicySection("6. Aggiornamenti dell'informativa e contatti", <String>[
          "In caso di cambiamenti sostanziali di questa informativa, chiederemo "
              "di nuovo il tuo consenso nell'app.",
          "Per domande o per esercitare i tuoi diritti sui dati, contatta: "
              "iptton@gmail.com",
        ]),
      ];

  @override
  String get declinedDialogTitle => "Rifiutare ed uscire?";

  @override
  String get declinedDialogBody =>
      "DshAPP non può essere usato senza accettare l'informativa sulla privacy. "
          "Se hai dubbi su singole clausole, tocca « Ripensaci », oppure scrivici "
          "per e-mail.";

  @override
  String get declineReconsider => "Ripensaci";

  @override
  String get declineAndExit => "Rifiuta ed esci";

  @override
  String fullPolicyLine(String url) =>
      "Informativa completa sulla privacy: $url";

  @override
  String get declineAction => "Non accetto";

  @override
  String get agreeAndContinue => "Accetto e continuo";

  @override
  String get welcomeTitle => "Benvenuto in DshAPP";

  @override
  String get welcomeSubtitle =>
      "Prima di usare l'app, leggi e accetta l'informativa sulla privacy";
}
