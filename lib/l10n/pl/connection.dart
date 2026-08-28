import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间波兰语(pl)实现;协议错误码与命令样例原样保留。

/// Polskie formy liczby: jeden (1) / dwa-cztery (2-4, bez 12-14) / pięć+.
String _p(int n, String one, String few, String many) {
  if (n == 1) return one;
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class ConnectionPl implements ConnectionL10n {
  const ConnectionPl();

  // ── Cordis 插件面板状态 ──
  @override
  String get cordisAwaitingApproval => 'Oczekuje na zatwierdzenie';

  @override
  String get cordisStarting => 'Uruchamianie';

  @override
  String get cordisRunning => 'Działa';

  @override
  String get cordisClientPending => 'Oczekuje na klienta WWW';

  @override
  String get cordisStopped => 'Zatrzymano';

  @override
  String get cordisFailed => 'Niepowodzenie';

  // ── Cordis 动作回执 ──
  @override
  String get approvalNotPending =>
      'Tego żądania zatwierdzenia nie ma już na liście oczekujących';

  @override
  String get approvalAlreadyResolved =>
      'To żądanie zatwierdzenia zostało już obsłużone';

  @override
  String get pluginMissingFromInventory =>
      'Wtyczki nie ma w ewidencji (możliwe, że została usunięta)';

  @override
  String get pluginNoRunnableVersion =>
      'Ta wtyczka nie ma wersji, którą można uruchomić';

  @override
  String get malformedActionResponse => 'Nieoczekiwany format odpowiedzi';

  @override
  String get noRunningInstance => 'Brak działającej instancji';

  @override
  String actionFailedReason(String reason) => 'Niepowodzenie ($reason)';

  @override
  String get actionFailedFallback => 'Operacja nieudana';

  @override
  String get actionTimedOut => 'Upłynął limit czasu operacji';

  @override
  String get fetchTimedOut => 'Upłynął limit czasu pobierania';

  @override
  String transportFailed(String detail) => 'Błąd transportu: $detail';

  // ── 内置工作模式 ──
  @override
  String get presetStandardName => 'Tryb standardowy';

  @override
  String get presetStandardDescription =>
      'Agent do programowania z pełnym zestawem możliwości: edycja plików, '
          'shell, wyszukiwanie w plikach i internecie, Skills, plan, cele, '
          'podagenci i przepływy pracy.';

  @override
  String get presetCodeName => 'Tryb PTC';

  @override
  String get presetCodeDescription =>
      'Wszystkie możliwości trybu standardowego, a narzędzia udostępnione '
          'przez Code Mode SDK, dzięki czemu model składa operacje '
          'wieloetapowe w jednym programie w TypeScript.';

  @override
  String get presetMinimalName => 'Tryb minimalny';

  @override
  String get presetMinimalDescription =>
      'Agent do programowania zaledwie z dwoma narzędziami: trwałym bash '
          'i str_replace_editor.';

  @override
  String get presetCordisName => 'Tryb tworzenia';

  @override
  String get presetCordisDescription =>
      'Do tworzenia własnych Agent preset: wszystko z trybu standardowego '
          'plus inspekcja w czasie działania, eksperymenty z wtyczkami '
          'i wskazówki do pisania preset.';

  // ── 工作模式切换业务错误码 ──
  @override
  String get presetErrInvalid =>
      'Nie udało się wczytać tego trybu na hoście (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'Sesja już wystartowała; tryb pracy jest zablokowany '
          '(agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Tego trybu nie ma; katalog mógł się zaktualizować '
          '(agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'Sesja jest powiązana z innym trybem pracy (agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Ten tryb nie obsługuje tej operacji (agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'Sesja jest zajęta; spróbuj ponownie za chwilę (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Sesji nie znaleziono lub została usunięta (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Nie udało się przełączyć trybu';

  @override
  String presetSwitchFailedCode(String code) =>
      'Nie udało się przełączyć trybu ($code)';

  @override
  String get presetStaleMountHint =>
      'Plik kompozycji tego trybu zmienił się, gdy host działał (często po '
          'aktualizacji dsh bez restartu); stara i nowa wersje są w konflikcie '
          'i ponowna próba nic nie da — zrestartuj hosta z dsh, aby przywrócić '
          'działanie';

  // ── 目录浏览 ──
  @override
  String hostUnreachable(String reason) =>
      'Nie można połączyć się z hostem: $reason';

  @override
  String get dirListTimeout =>
      'Upłynął limit czasu wczytywania katalogu';

  @override
  String get dirListFailedFallback => 'Nie udało się wczytać katalogu';

  @override
  String get dirUnreadableFallback =>
      'Katalog jest nieczytelny (brak uprawnień albo to nie folder)';

  @override
  String get pickerModeBrowse =>
      'Host używa natywnego selektora; zdalne przeglądanie katalogu jest '
          'niedostępne';

  @override
  String get pathInvalidFallback => 'Nieprawidłowa ścieżka';

  @override
  String dirListFailedAt(String path, String base) =>
      'Nie można odczytać „$path”: $base';

  @override
  String get dirExistsFallback => 'Folder o tej nazwie już istnieje';

  @override
  String get dirCreateFailedFallback => 'Nie udało się utworzyć folderu';

  @override
  String get pickerModeOperate =>
      'Host używa natywnego selektora; zdalne operacje na katalogu są '
          'niedostępne';

  @override
  String get folderNameInvalidFallback => 'Nieprawidłowa nazwa folderu';

  // ── 子代理 ──
  @override
  String subagentDiagnosticTitle(String reason) => 'Diagnostyka ($reason)';

  @override
  String get subagentNotFound => 'Podagent nie istnieje albo wygasł';

  @override
  String get subagentParentUnavailable =>
      'Sesja nadrzędna jest niedostępna; ten podagent nie może być obsługiwany';

  @override
  String get subagentNotResumable =>
      'Z tym podagentem nie można kontynuować rozmowy (jednorazowe wykonanie '
          'albo już zakończone)';

  @override
  String get subagentUnauthorized => 'Brak dostępu do tego podagenta';

  @override
  String get subagentDeliveryUnavailable =>
      'Dostarczanie wiadomości podagenta jest tymczasowo niedostępne; '
          'spróbuj ponownie za chwilę';

  @override
  String get subagentCatalogDiagnostic =>
      'Katalog podagentów ma problemy diagnostyczne; część wierszy jest '
          'niewykorzystywalna';

  @override
  String opFailedTyped(String type) => 'Operacja nieudana ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Upłynął limit czasu żądania: $detail';

  @override
  String opFailedDetail(String detail) => 'Operacja nieudana: $detail';

  // ── 登录与配对 ──
  @override
  String unreachable(String authority, String detail) =>
      'Nie można połączyć się z $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Połączenie przerwane: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'Błąd uzgadniania TLS: $detail';

  @override
  String get gatewayResponseNotJson => 'Odpowiedź bramy to nie JSON';

  @override
  String get gatewayMissingToken =>
      'W odpowiedzi bramy brakuje tokenu';

  @override
  String get wrongPassword => 'Nieprawidłowe hasło';

  @override
  String get passwordLoginDisabled =>
      'Na tej bramie logowanie hasłem jest wyłączone; użyj parowania';

  @override
  String get tooManyAttempts =>
      'Za dużo prób; spróbuj ponownie później';

  @override
  String gatewayHttpError(int status) => 'Błąd bramy (HTTP $status)';

  @override
  String get gatewayNotJsonObject =>
      'Odpowiedź bramy nie jest obiektem JSON';

  @override
  String get pairCodeConflictRetry =>
      'Kolizja przy tworzeniu kodu parowania; spróbuj ponownie';

  // ── 斜杠命令 ──
  @override
  String unknownCommandName(String name) => 'Nieznane polecenie /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Katalog poleceń nie jest gotowy; odmówiono wykonania /$name';

  @override
  String commandExecuteFailed(String detail) =>
      'Nie udało się wykonać polecenia: $detail';

  @override
  String get commandExecuteTimeout =>
      'Upłynął limit czasu wykonania polecenia';

  // ── 消息反馈 ──
  @override
  String get ratingStale => 'Ocena jest nieaktualna; spróbuj ponownie';

  @override
  String noteTooLarge(int maxBytes) =>
      'Notatka jest zbyt długa (limit — $maxBytes '
          '${_p(maxBytes, 'znak', 'znaki', 'znaków')})';

  @override
  String get feedbackReadTimeout =>
      'Upłynął limit czasu odczytu opinii';

  @override
  String get ratingSubmitTimeout =>
      'Upłynął limit czasu wysyłania oceny';

  @override
  String get ratingWithdrawTimeout =>
      'Upłynął limit czasu cofania oceny';

  // ── 图片附件本地预拒 ──
  @override
  String imageCountExceeded(int count, int max) =>
      'Za dużo obrazów ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Nieobsługiwany typ multimediów: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Obraz jest zbyt duży ($bytes > $max '
          '${_p(bytes, 'bajt', 'bajty', 'bajtów')})';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Przekroczony limit pikseli ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'Łączny rozmiar obrazów wiadomości przekroczył limit ($total > $max '
          '${_p(total, 'bajt', 'bajty', 'bajtów')})';
}
