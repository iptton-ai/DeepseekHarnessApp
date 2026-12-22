import 'package:singleman/l10n/sections/pairing.dart';

// pairing 命名空间波兰语(pl)实现;„Mobile Access”、pair.sh、dsh web
// 等为远端界面字面,保留原文。引号 „ ”。

class PairingPl implements PairingL10n {
  const PairingPl();

  // ── 配对页 ──
  @override
  String get title => 'Parowanie';

  @override
  String get heroSemantics =>
      'Ilustracja bezpiecznego połączenia telefonu z komputerem';

  @override
  String get chooseMethodHint =>
      'Połącz się z komputerem z DSH dowolną z metod';

  @override
  String get scanPairRecommended => 'Parowanie przez kod QR (zalecane)';

  @override
  String get pasteInviteRecommended =>
      'Wklej zaproszenie do parowania (zalecane)';

  @override
  String get scanInviteHint =>
      'Zeskanuj kod QR z okna „Mobile Access” na Macu — adres bramy jest '
      'zaszyty w kodzie, adres wpisany poniżej nie jest używany';

  @override
  String get pasteInviteHint =>
      'Wklej link-zaproszenie skopiowany z okna „Mobile Access” na Macu — '
      'adres bramy jest zaszyty w zaproszeniu, adres wpisany poniżej nie '
      'jest używany';

  @override
  String get orManualPairing => 'Lub parowanie ręczne';

  @override
  String detectedInviteHint(String target) => 'Wykryto zaproszenie · $target';

  @override
  String get detectedInviteAction => 'Połącz';

  @override
  String get gatewayLabel => 'Adres bramy (parowanie ręczne)';

  @override
  String get gatewayHelper =>
      'Wpisz adres bramy → wygeneruj kod parowania → wpisz go w oknie '
      '„Mobile Access” na Macu; wklejony „goły” 10-cyfrowy kod też trafia '
      'na ten adres';

  @override
  String deviceNameLabel(String name) => 'Nazwa urządzenia · $name';

  @override
  String get localDeviceName => 'To urządzenie';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin nie zawiera ważnego zaproszenia do parowania (zeskanuj kod QR '
      'z sekcji „Mobile Access” w dsh web; albo zeskanuj aparatem '
      'systemowym, naciśnij „Kopiuj” na stronie docelowej i wklej tutaj)';

  @override
  String get scanOrigin => 'Zeskanowana treść';

  @override
  String get clipboardOrigin => 'Treść schowka';

  @override
  String get directConnectTitle => "Bezpośrednio";

  @override
  String directConnectHint(String label) =>
      'Bezpośrednio do $label (ta sama sieć LAN / Tailscale, bez bramy przekaźnikowej)';

  @override
  String get directConnectAction => "Połączenie bezpośrednie";

  @override
  String directConnectFailed(String detail) =>
      'Połączenie bezpośrednie nie powiodło się: $detail';

  @override
  String get badAddressFormat =>
      'Nieprawidłowy format adresu — obsługiwane są tylko http:// lub https://';

  @override
  String pairStartFailed(String detail) =>
      'Nie udało się rozpocząć parowania: $detail';

  @override
  String pollFailed(String message) => 'Błąd odpytywania: $message';

  @override
  String get codeAlreadyUsed =>
      'Ten kod parowania został już użyty. Zacznij od nowa';

  @override
  String tokenExpiredNotice(String date) =>
      'Token parowania wygasł $date. Sparuj ponownie, skanując kod QR';

  @override
  String get tokenRejectedNotice =>
      'To parowanie nie jest już ważne (token odrzucony przez bramę). Sparuj ponownie';

  @override
  String get codeExpired => 'Kod parowania wygasł. Zacznij od nowa';

  @override
  String confirmFailed(String detail) =>
      'Nie udało się potwierdzić parowania: $detail';

  @override
  String selfCode(String code) => 'Twój kod $code';

  @override
  String get waitingNoInvite =>
      'Wpisz ten kod na stronie „Mobile Access” w dsh web na Macu '
      '(lub w terminalu pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Zaproszenie przez QR od $label jest gotowe (brama $authority); '
      'Mac przyjmie je automatycznie:';

  @override
  String get codeValidDuration => 'Ważny 10 minut';

  @override
  String get waitingForHost => 'Oczekiwanie na przyjęcie przez komputer…';

  @override
  String get cancelAction => 'Anuluj';

  @override
  String get pickMatchingHostCode =>
      'Wybierz kod hosta zgodny z tym wyświetlanym w terminalu Maca';

  @override
  String anchoredHostCode(String formatted) =>
      'Mac, z którym się łączysz, powinien pokazywać kod hosta $formatted';

  @override
  String inviteOfferHint(String label) =>
      'Od $label — zielona karta to ten Mac, z którego pochodzi zeskanowany '
      'kod QR';

  @override
  String get verifyMatchGuidance =>
      'Jeśli kod zgadza się z tym na ekranie docelowego Maca, potwierdź, '
      'dotykając ikony ✓ po prawej stronie karty';

  @override
  String get verifyMismatchWarning =>
      'Pojawił się niezgodny kod → możliwe złośliwe połączenie: twoja brama '
      '(gateway) mogła zostać przejęta. Nie wybieraj tej karty';

  @override
  String get scanMatchedBadge => 'Dopasowanie ze skanu';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · tunel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Potwierdzanie parowania…';

  @override
  String get switchPairedHost => 'Przełącz na sparowany host';

  @override
  String get tapToSwitchHost => 'Dotknij, aby przełączyć na tego hosta';

  @override
  String get generatePairingCode => 'Wygeneruj kod parowania';

  // ── 扫码页 ──
  @override
  String get qrScanTitle => 'Parowanie przez QR';

  @override
  String get aimAtQrHint =>
      'Wyceluj aparat w kod QR sekcji „Mobile Access” w dsh web na Macu';

  @override
  String get torchOffTooltip => 'Wyłącz latarkę';

  @override
  String get torchOnTooltip => 'Włącz latarkę';

  @override
  String get pasteFromClipboard => 'Wklej ze schowka';

  @override
  String get cameraDeniedMessage =>
      'Odmówiono dostępu do kamery.\nZezwól DshAPP na korzystanie z kamery '
      'w ustawieniach systemu i spróbuj ponownie, albo zeskanuj aparatem '
      'systemowym, naciśnij „Kopiuj” na stronie docelowej i wróć tutaj, '
      'aby wkleić.';

  @override
  String cameraUnavailable(String code) =>
      'Aparat niedostępny ($code).\nMożesz spróbować ponownie albo wkleić '
      'zaproszenie ze schowka.';

  @override
  String get retryAction => 'Ponów';

  // ── 隐私门 ──
  @override
  String get communityDisclaimer =>
      'Ta aplikacja to wydanie społecznościowe, oficjalnie niewiązane '
      'z DeepSeek Harness; służy wygodnemu mobilnemu dostępowi do '
      'DeepSeek Harness na komputerze z urządzeń HarmonyOS.';

  @override
  List<String> get summaryPoints => const <String>[
    'Narzędzie kontroli terminala dewelopera dla DeepSeek Harness (dsh), '
        'stworzone dla programistów',
    'Nie zbiera żadnych danych — bez kont, reklam, statystyk ani śledzenia',
    'Nie świadczy usług backendowych ani LLM; usługami dostarcza host, '
        'z którym sam nawiązujesz połączenie',
    'Połączenie sieciowe powstaje dopiero po naciśnięciu „Zgadzam się”; '
        'cele połączeń konfigurujesz wyłącznie sam',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Jak zbieramy i wykorzystujemy informacje', <String>[
      'DshAPP nie zbiera danych osobowych: brak systemu kont, zbierania '
          'identyfikatorów urządzenia, SDK analitycznych/reklamowych/'
          'śledzących oraz raportów o awariach.',
      'Treść Twoich sesji przekazywana jest wyłącznie między Twoim '
          'urządzeniem a skonfigurowanym samodzielnie hostem; nie '
          'uczestniczymy w tej wymianie i jej nie widzimy.',
    ]),
    PolicySection('2. Jak świadczone są usługi', <String>[
      'Ta aplikacja to narzędzie kontrolne dla narzędzia programistycznego '
          'DeepSeek Harness (dsh); sama nie świadczy żadnych usług '
          'backendowych ani LLM.',
      'Wszystkie usługi pochodzą z backendu, z którym łączysz się (jako '
          'deweloper), oraz z samego DeepSeek Harness.',
    ]),
    PolicySection('3. Dane lokalne i przechowywanie', <String>[
      'Aplikacja przechowuje tylko lokalnie: dane uwierzytelniające '
          'parowania (token urządzenia), nazwę urządzenia i preferencje '
          'interfejsu; odinstalowanie usuwa wszystko.',
      'Nazwa urządzenia wysyłana jest tylko do Twojej bramy podczas '
          'parowania lub połączenia — dla listy „sparowanych urządzeń” '
          'po stronie hosta.',
    ]),
    PolicySection('4. Uprawnienia systemowe', <String>[
      'Uprawnienie sieciowe: łączenie ze skonfigurowanymi przez Ciebie '
          'hostem i bramą, przesyłanie sesji i poleceń sterujących.',
      'Uprawnienie do kamery (mobilne Android/iOS/OHOS): wyłącznie do '
          'skanowania kodów QR parowania; bez zdjęć i nagrywania. Odmowa '
          'nie wpływa na inne funkcje — pozostaje ręczne wpisywanie lub '
          'parowanie przez schowek. Wersja desktopowa nigdy nie żąda '
          'kamery.',
    ]),
    PolicySection('5. Twoje prawa', <String>[
      'Możesz w każdej chwili cofnąć uprawnienia w ustawieniach systemu; '
          'usunąć wszystkie dane lokalne, odinstalowując aplikację; jeśli '
          'nie zgadzasz się z polityką, możesz w każdej chwili zamknąć '
          'aplikację.',
    ]),
    PolicySection('6. Aktualizacje polityki i kontakt z nami', <String>[
      'Gdy polityka zmieni się istotnie, ponownie poprosimy o zgodę '
          'w aplikacji.',
      'Pytania i realizacja praw dotyczących danych: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Odrzucić i wyjść?';

  @override
  String get declinedDialogBody =>
      'Bez zaakceptowania Polityki prywatności nie można korzystać z DshAPP. '
      'Jeśli masz wątpliwości co do poszczególnych punktów, wybierz '
      '„Przemyśl to”, albo napisz do nas e-mail.';

  @override
  String get declineReconsider => 'Przemyśl to';

  @override
  String get declineAndExit => 'Odrzuć i wyjść';

  @override
  String fullPolicyLine(String url) => 'Pełna polityka prywatności: $url';

  @override
  String get declineAction => 'Odrzuć';

  @override
  String get agreeAndContinue => 'Akceptuję i kontynuuję';

  @override
  String get welcomeTitle => 'Witamy w DshAPP';

  @override
  String get welcomeSubtitle =>
      'Przed użyciem przeczytaj Politykę prywatności i zaakceptuj ją';
}
