import 'package:singleman/l10n/sections/connection.dart';

// pt 语言实现:connection 命名空间。欧洲葡语(pt-PT):ligação/
// palavra-passe/encaminhável;错误码括号保留,便于对照协议排查。
class ConnectionPt implements ConnectionL10n {
  const ConnectionPt();

  @override
  String get cordisAwaitingApproval => 'Pendente de aprovação';

  @override
  String get cordisStarting => 'A iniciar';

  @override
  String get cordisRunning => 'Em execução';

  @override
  String get cordisClientPending => 'À espera do cliente web';

  @override
  String get cordisStopped => 'Parado';

  @override
  String get cordisFailed => 'Falhou';

  @override
  String get approvalNotPending =>
      'Esse pedido de aprovação já não está pendente';

  @override
  String get approvalAlreadyResolved =>
      'Esse pedido de aprovação já foi tratado';

  @override
  String get pluginMissingFromInventory =>
      'O plugin não está no inventário (talvez tenha sido eliminado)';

  @override
  String get pluginNoRunnableVersion =>
      'Este plugin não tem nenhuma versão executável';

  @override
  String get malformedActionResponse => 'Formato de resposta inesperado';

  @override
  String get noRunningInstance => 'Nenhuma instância em execução';

  @override
  String actionFailedReason(String reason) => 'Falhou ($reason)';

  @override
  String get actionFailedFallback => 'Falha na operação';

  @override
  String get actionTimedOut => 'Tempo limite da operação excedido';

  @override
  String get fetchTimedOut => 'Tempo limite da obtenção excedido';

  @override
  String transportFailed(String detail) => 'Falha no transporte: $detail';

  @override
  String get presetStandardName => 'Modo padrão';

  @override
  String get presetStandardDescription =>
      'Um agente de programação completo: edição de ficheiros, shell, obtenção de '
          'ficheiros e web, competências, plano, objetivos, subagentes e fluxos de trabalho.';

  @override
  String get presetCodeName => 'Modo PTC';

  @override
  String get presetCodeDescription =>
      'Tudo no modo padrão, com as ferramentas expostas através do Code Mode SDK, '
          'para o modelo compor operações de vários passos num único programa TypeScript.';

  @override
  String get presetMinimalName => 'Modo minimalista';

  @override
  String get presetMinimalDescription =>
      'Um agente de programação com apenas duas ferramentas: bash persistente e '
          'str_replace_editor.';

  @override
  String get presetCordisName => 'Modo criador';

  @override
  String get presetCordisDescription =>
      'Para criar predefinições de agente personalizadas: tudo no modo padrão, mais '
          'inspeção do runtime, experimentação de plugins e orientação de autoria '
          'de predefinições.';

  @override
  String get presetErrInvalid =>
      'Falha ao carregar este modo no anfitrião (agent-preset-invalid)';

  @override
  String get presetErrLocked =>
      'A sessão já começou; o modo de trabalho está bloqueado (agent-preset-locked)';

  @override
  String get presetErrNotFound =>
      'Este modo não existe; o catálogo pode ter mudado (agent-preset-not-found)';

  @override
  String get presetErrConflict =>
      'A sessão está associada a outro modo de trabalho (agent-preset-conflict)';

  @override
  String get presetErrReadOnly =>
      'Este modo não suporta esta operação (agent-preset-read-only)';

  @override
  String get presetErrBusy =>
      'A sessão está ocupada; tente novamente dentro de instantes (agent-busy)';

  @override
  String get presetErrSessionNotFound =>
      'Sessão inexistente ou eliminada (session-not-found)';

  @override
  String get presetSwitchFailedFallback => 'Falha ao mudar';

  @override
  String presetSwitchFailedCode(String code) => 'Falha ao mudar ($code)';

  @override
  String get presetStaleMountHint =>
      'O ficheiro de composição deste modo mudou com o anfitrião em execução '
          '(frequentemente uma atualização do dsh sem reinício); as versões antiga e '
          'nova entram em conflito e repetir não resolve — reinicie o anfitrião dsh '
          'para recuperar';

  @override
  String hostUnreachable(String reason) =>
      'Não é possível ligar ao anfitrião: $reason';

  @override
  String get dirListTimeout =>
      'Tempo limite excedido ao carregar o diretório';

  @override
  String get dirListFailedFallback => 'Falha ao carregar o diretório';

  @override
  String get dirUnreadableFallback =>
      'Este diretório não é legível (sem permissões ou não é uma pasta)';

  @override
  String get pickerModeBrowse =>
      'O anfitrião utiliza o seu seletor nativo; não é possível navegar diretórios remotamente';

  @override
  String get pathInvalidFallback => 'Caminho inválido';

  @override
  String dirListFailedAt(String path, String base) =>
      'Não é possível ler «$path»: $base';

  @override
  String get dirExistsFallback => 'Já existe uma pasta com esse nome';

  @override
  String get dirCreateFailedFallback => 'Falha ao criar a pasta';

  @override
  String get pickerModeOperate =>
      'O anfitrião utiliza o seu seletor nativo; não é possível operar diretórios remotamente';

  @override
  String get folderNameInvalidFallback => 'Nome de pasta inválido';

  @override
  String subagentDiagnosticTitle(String reason) => 'Diagnóstico ($reason)';

  @override
  String get subagentNotFound => 'O subagente não existe ou expirou';

  @override
  String get subagentParentUnavailable =>
      'A sessão pai não está disponível; não é possível operar este subagente';

  @override
  String get subagentNotResumable =>
      'Este subagente não pode ser continuado (execução única ou já terminado)';

  @override
  String get subagentUnauthorized => 'Sem acesso a este subagente';

  @override
  String get subagentDeliveryUnavailable =>
      'A entrega de mensagens do subagente está temporariamente indisponível; '
          'tente novamente dentro de instantes';

  @override
  String get subagentCatalogDiagnostic =>
      'O catálogo de subagentes tem problemas de diagnóstico; algumas linhas '
          'ficaram inutilizáveis';

  @override
  String opFailedTyped(String type) => 'Falha na operação ($type)';

  @override
  String requestTimeoutDetail(String detail) =>
      'Tempo limite do pedido excedido: $detail';

  @override
  String opFailedDetail(String detail) => 'Falha na operação: $detail';

  @override
  String unreachable(String authority, String detail) =>
      'Não é possível ligar a $authority: $detail';

  @override
  String connectionInterrupted(String detail) =>
      'Ligação interrompida: $detail';

  @override
  String tlsHandshakeFailed(String detail) =>
      'Falha na negociação TLS: $detail';

  @override
  String get gatewayResponseNotJson => 'A resposta do gateway não é JSON';

  @override
  String get gatewayMissingToken =>
      'A resposta do gateway não inclui token';

  @override
  String get wrongPassword => 'Palavra-passe incorreta';

  @override
  String get passwordLoginDisabled =>
      'Este gateway tem o início de sessão por palavra-passe desativado; '
          'utilize o emparelhamento';

  @override
  String get tooManyAttempts =>
      'Demasiadas tentativas; tente novamente mais tarde';

  @override
  String gatewayHttpError(int status) => 'Erro do gateway (HTTP $status)';

  @override
  String get gatewayNotJsonObject =>
      'A resposta do gateway não é um objeto JSON';

  @override
  String get pairCodeConflictRetry =>
      'Colisão do código de emparelhamento; tente novamente';

  @override
  String unknownCommandName(String name) => 'Comando desconhecido /$name';

  @override
  String commandDirectoryNotReady(String name) =>
      'Catálogo de comandos não preparado; execução de /$name recusada';

  @override
  String commandExecuteFailed(String detail) =>
      'Falha na execução do comando: $detail';

  @override
  String get commandExecuteTimeout =>
      'Tempo limite da execução do comando excedido';

  @override
  String get ratingStale =>
      'A sua avaliação ficou desatualizada; tente novamente';

  @override
  String noteTooLarge(int maxBytes) =>
      'Nota demasiado longa (limite de $maxBytes caracteres)';

  @override
  String get feedbackReadTimeout =>
      'Tempo limite excedido ao ler os comentários';

  @override
  String get ratingSubmitTimeout =>
      'Tempo limite excedido ao enviar a avaliação';

  @override
  String get ratingWithdrawTimeout =>
      'Tempo limite excedido ao retirar a avaliação';

  @override
  String imageCountExceeded(int count, int max) =>
      'Imagens a mais ($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) =>
      'Tipo multimédia não suportado: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) =>
      'Imagem demasiado grande ($bytes > $max bytes)';

  @override
  String pixelsExceeded(int pixels, int max) =>
      'Orçamento de píxeis excedido ($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      'As imagens da mensagem excedem o limite total de bytes ($total > $max)';
}
