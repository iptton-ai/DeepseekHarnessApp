import 'package:singleman/l10n/sections/chat.dart';

// pt 语言实现:chat 命名空间。欧洲葡语(pt-PT):A carregar…/Guardar/
// Eliminar/ficheiro/ecrã/ligação/utilizador;杜绝巴西葡语用词
// (Carregando/Salvar/Excluir/Tela/arquivo/usuário 一律不用)。
class ChatPt implements ChatL10n {
  const ChatPt();

  // ── 审批/问答应答 ──
  @override
  String get approvalChannelUnavailable => 'Canal de aprovação indisponível';
  @override
  String get approvalLateProcessed =>
      'Esta aprovação já foi tratada (resposta tardia)';
  @override
  String get approvalRejectedFormat =>
      'Resposta de aprovação rejeitada: formato de resposta inválido';
  @override
  String approvalSendFailed(Object error) =>
      'Falha ao enviar a resposta de aprovação: $error';
  @override
  String get questionChannelUnavailable => 'Canal de interação indisponível';
  @override
  String answerIncomplete(String detail) => 'Resposta incompleta: $detail';
  @override
  String get questionLateProcessed =>
      'Esta pergunta já foi tratada (resposta tardia)';
  @override
  String get answerRejectedFormat =>
      'Resposta rejeitada: formato de resposta inválido';
  @override
  String answerSendFailed(Object error) => 'Falha ao enviar a resposta: $error';
  @override
  String get queueRemoveFailed =>
      'Não foi possível remover: esta mensagem pode estar já a ser enviada';
  @override
  String get steerApplyFailed =>
      'Não foi possível intervir: esta mensagem pode estar já a ser enviada';
  @override
  String get imagesNotSupported =>
      'O envio de imagens não é suportado nesta ligação';

  // ── 侧栏与标题栏动作 ──
  @override
  String get settingsTooltip => 'Definições';
  @override
  String get newSessionTooltip => 'Nova sessão';
  @override
  String get sessionListTooltip => 'Lista de sessões';
  @override
  String get expandSidebarTooltip => 'Expandir barra lateral';
  @override
  String get collapseSidebarTooltip => 'Recolher barra lateral';
  @override
  String get newSessionHereTooltip => 'Nova sessão (área de trabalho atual)';
  @override
  String get newWorkspaceTooltip => 'Nova área de trabalho';
  @override
  String get selectSessionFirst => 'Selecione primeiro uma sessão';
  @override
  String get searchHint => 'Pesquisar sessões ou áreas de trabalho';
  @override
  String get closeSearchTooltip => 'Fechar pesquisa';
  @override
  String get addWorkspaceTooltip => 'Adicionar área de trabalho';
  @override
  String orderModeTooltip(String modeLabel) => 'Ordem: $modeLabel';
  @override
  String groupModeTooltip(String modeLabel) => 'Agrupamento: $modeLabel';

  // ── 远端内容搜索状态行 ──
  @override
  String get searchingStatus => 'A pesquisar…';
  @override
  String get remoteSearchUnavailable =>
      'Pesquisa de conteúdo indisponível; apenas correspondências no título';
  @override
  String searchResultLimit(int count) => count == 1
      ? 'A mostrar apenas o primeiro resultado'
      : 'A mostrar apenas os primeiros $count resultados';

  // ── 连接状态横幅与徽标 ──
  @override
  String disconnectReason(String reason) => 'Motivo da desligação: $reason';
  @override
  String get connectionDownNotice =>
      'Ligação perdida. Rascunho guardado; envie-o novamente ao religar';
  @override
  String get connectionConnectingNotice =>
      'A ligar ao anfitrião; pode continuar a editar o rascunho';
  @override
  String get reconnectNow => 'Religar agora';
  @override
  String get phaseConnected => 'Ligado';
  @override
  String get phaseConnecting => 'A ligar';
  @override
  String get phaseDisconnected => 'Desligado · a tentar novamente';
  @override
  String connectedGeneration(int generation) =>
      'Ligado · geração de ligação $generation';

  // ── 历史装载与会话分叉错误 ──
  @override
  String get historyLoadFailedTitle =>
      'Não é possível carregar o histórico neste momento';
  @override
  String get reloadAction => 'Voltar a carregar';
  @override
  String historyLoadFailed(Object error) =>
      'Falha ao carregar o histórico: $error';
  @override
  String get historyLoadFailedPrefix => 'Falha ao carregar o histórico:';
  @override
  String forkFailed(Object error) => 'Falha ao bifurcar: $error';

  // ── 会话行菜单与重命名对话框 ──
  @override
  String get renameAction => 'Mudar nome';
  @override
  String get forkHereAction => 'Bifurcar aqui';
  @override
  String get exportZipAction => 'Exportar ZIP';
  @override
  String get renameSessionTitle => 'Mudar nome da sessão';
  @override
  String get newTitleHint => 'Novo título';
  @override
  String get cancelAction => 'Cancelar';
  @override
  String get confirmAction => 'OK';
  @override
  String get closeAction => 'Fechar';
  @override
  String get saveAction => 'Guardar';
  @override
  String get retryAction => 'Repetir';
  @override
  String get brandSubtitle => 'Bancada de trabalho de IA';

  // ── 主机切换 ──
  @override
  String get switchHostTooltip => 'Mudar de anfitrião';
  @override
  String get addHostPairAction => 'Adicionar anfitrião (emparelhar)';

  // ── 空态引导 ──
  @override
  String get emptyHeroImageLabel =>
      'Ilustração da bancada de trabalho do DshAPP';
  @override
  String get readyToStartTitle => 'Pronto para começar?';
  @override
  String get emptyConversationGuide =>
      'Escolha uma sessão ou crie uma nova na barra lateral.\n'
      'Descreva um objetivo, cole código ou utilize um comando /.';
  @override
  String get hintPillCode => 'Colaboração em código';
  @override
  String get hintPillIdeas => 'Organizar ideias';
  @override
  String get hintPillTasks => 'Executar tarefas';
  @override
  String get emptyConversationFooter =>
      'Selecione ou crie uma sessão para começar a conversar';
  @override
  String get noMatchingSessions => 'Sem sessões correspondentes';
  @override
  String get tryAnotherKeyword => 'Experimente outras palavras-chave';
  @override
  String get noSessionsYet => 'Ainda não há sessões';
  @override
  String get startWithPlusHint =>
      'Toque no + junto a uma área de trabalho para iniciar uma conversa';

  // ── 工作区/工作模式/访问模式选择 ──
  @override
  String get ungroupedLabel => 'Sem agrupar';
  @override
  String get switchWorkspaceTitle => 'Mudar de área de trabalho';
  @override
  String get workModeSheetTitle => 'Modo de trabalho';
  @override
  String get switchingNow => 'A mudar';
  @override
  String get noWorkModesAvailable =>
      'Este anfitrião não tem modos de trabalho disponíveis';
  @override
  String get defaultLabel => 'Por omissão';
  @override
  String get standardModeLabel => 'Padrão';
  @override
  String get modelCommandDescription => 'Mudar o modelo desta sessão';
  @override
  String presetCatalogLoadFailed(String detail) =>
      'Falha ao carregar o catálogo de predefinições: $detail';
  @override
  String workModeSwitchFailed(Object error) => 'Falha ao mudar: $error';
  @override
  String accessSwitchFailed(Object error) => 'Falha ao mudar: $error';
  @override
  String get accessModeSheetTitle => 'Modo de acesso';
  @override
  String get permissionReadOnly => 'Só leitura';
  @override
  String get permissionWorkspaceWrite => 'Escrita na área de trabalho';
  @override
  String get permissionFullAccess => 'Acesso total';
  @override
  String get confirmFullAccessTitle => 'Ativar o acesso total?';
  @override
  String get fullAccessWarningBody =>
      '«Acesso total» (danger-full-access) concede às ferramentas permissões '
      'ilimitadas sobre o sistema de ficheiros e a execução de comandos.';
  @override
  String get riskAcceptContinue => 'Compreendo o risco, continuar';

  // ── goal 面板 dock 与标题栏 ──
  @override
  String get createGoalTitle => 'Novo objetivo';
  @override
  String get editGoalTitle => 'Editar objetivo';
  @override
  String get objectiveHint => 'Descrição do objetivo';
  @override
  String goalOperationFailed(Object error) =>
      'Falha na operação do objetivo: $error';
  @override
  String get trajectoryTooltip => 'Trajetória';
  @override
  String get dismissErrorTooltip => 'Ignorar erro';
  @override
  String commandDirectoryNotReady(String name) =>
      'O catálogo de comandos ainda não está pronto; não é possível interpretar '
      '/$name, tente novamente dentro de instantes';
  @override
  String commandExecuteFailed(Object error) =>
      'Falha na execução do comando: $error';

  // ── composer ──
  @override
  String get composerPlaceholder => 'Escreva uma mensagem';
  @override
  String sendFailedFallback(Object error) => 'Falha ao enviar: $error';
  @override
  String get commandsTooltip => 'Comandos';
  @override
  String get addImageTooltip => 'Adicionar imagens';
  @override
  String get modelChipPlaceholder => 'Modelo';
  @override
  String get sendLabel => 'Enviar';
  @override
  String get stopLabel => 'Parar';

  // ── 节点流公共控件 ──
  @override
  String get scrollToBottomTooltip => 'Ir para o fim';
  @override
  String get loadEarlierLabel => 'Carregar anteriores';
  @override
  String get loadingEarlierLabel => 'A carregar…';

  // ── 用户/助手气泡 ──
  @override
  String get steeringBadge => 'Intervenção';
  @override
  String get copyMessageTooltip => 'Copiar mensagem';
  @override
  String get generatingBadge => 'A gerar';
  @override
  String get copiedTooltip => 'Copiado';
  @override
  String get copyFullTextTooltip => 'Copiar todo o texto';
  @override
  String get forkFromHereTooltip => 'Bifurcar uma nova sessão a partir daqui';

  // ── think 折叠块 ──
  @override
  String get thinkingTitle => 'Processo de raciocínio';
  @override
  String get thinkingEllipsis => 'A raciocinar…';
  @override
  String get thinkingBadge => 'A raciocinar';
  @override
  String thinkTruncatedSuffix(int total) =>
      '…(truncado; $total caracteres no total)';
  @override
  String get thinkFullTextTitle => 'Texto integral do raciocínio';
  @override
  String get viewFullThinkingLabel => 'Ver o raciocínio completo';

  // ── cartão de grupo de processo e controle de turno (visualização de etapas) ──
  @override
  String get processKindThinking => 'Raciocínio';

  @override
  String get processSummarySeparator => ', ';

  @override
  String processStepsCount(int count) =>
      count == 1 ? '1 passo' : '$count passos';

  @override
  String turnCompletedTook(String duration) => 'Concluído em $duration';

  @override
  String get turnCompletedLabel => 'Concluído';

  @override
  String get turnStoppedLabel => 'Parado';

  @override
  String get turnFailedLabel => 'Falhou';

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
  String toolErrorLine(Object error) => 'Erro: $error';
  @override
  String get toolInputLabel => 'Entrada';
  @override
  String get toolOutputLabel => 'Saída';
  @override
  String get clipboardCopiedToast => 'Copiado para a área de transferência';
  @override
  String get copyButtonLabel => 'Copiar';
  @override
  String get viewFullscreenButtonLabel => 'Ver em ecrã inteiro';
  @override
  String get copyAllTooltip => 'Copiar tudo';
  @override
  String get fullscreenCloseTooltip => 'Fechar';
  @override
  String toolHeaderLine(String toolName) => 'Ferramenta: $toolName';
  @override
  String callIdLine(String callId) => 'ID da chamada: $callId';
  @override
  String toolInputBlock(String input) => '\nEntrada:\n$input';
  @override
  String toolOutputBlock(String output) => '\nSaída:\n$output';
  @override
  String toolErrorBlock(String error) => '\nErro:\n$error';
  @override
  String displayTruncatedSuffix(int total) =>
      '…(truncado; $total caracteres no total — veja em ecrã inteiro para o resto)';
  @override
  String get statusRunning => 'Em execução';
  @override
  String get statusSuccess => 'Sucesso';
  @override
  String get statusFailed => 'Falhado';
  @override
  String get statusInterrupted => 'Interrompido';
  @override
  String get toolNameTerminal => 'Comando de terminal';
  @override
  String get toolNameReadFile => 'Ler ficheiro';
  @override
  String get toolNameWriteFile => 'Escrever ficheiro';
  @override
  String get toolNameEditFile => 'Editar ficheiro';
  @override
  String get toolNameFindFiles => 'Localizar ficheiros';
  @override
  String get toolNameSearchContent => 'Pesquisar conteúdo';
  @override
  String get toolNameUpdateTodos => 'Atualizar lista de tarefas';
  @override
  String get toolNameWebSearch => 'Pesquisa web';
  @override
  String get toolNameRunCode => 'Executar código';
  @override
  String get toolNameAskUser => 'Fazer-lhe uma pergunta';
  @override
  String get toolNameManageGoals => 'Gestão de objetivos';
  @override
  String get toolNameInvokeSkill => 'Invocar competência';
  @override
  String get toolNameWorkflowCard => 'Fluxo de trabalho';
  @override
  String get toolNameSubagent => 'Subagente';
  @override
  String get codeCopyTooltip => 'Copiar código';

  // ── todo 快照卡 ──
  @override
  String todoAllDone(int total) =>
      'Plano concluído ($total ${total == 1 ? 'item' : 'itens'})';
  @override
  String todoProgress(int total, int done) =>
      'Plano: $total ${total == 1 ? 'item' : 'itens'} · concluídos: $done';

  // ── 压缩检查点行 ──
  @override
  String get compactionStartLabel => 'Compactação iniciada';
  @override
  String get compactionEndLabel => 'Compactação terminada';
  @override
  String get compactionSummaryLabel => 'Resumo da compactação';
  @override
  String get compactionPruneLabel => 'Limpeza da compactação';
  @override
  String get compactionGenericLabel => 'Compactação';
  @override
  String compactionMessagesDetail(int count) =>
      count == 1 ? 'Compactou 1 mensagem' : 'Compactou $count mensagens';

  // ── 重试/错误内联细行 ──
  @override
  String retryAttemptRange(int attempt, int maxRetries) =>
      '(tentativa $attempt/$maxRetries)';
  @override
  String retryAttemptSingle(int attempt) => '(tentativa $attempt)';
  @override
  String retryTitle(String attemptSuffix) =>
      attemptSuffix.isEmpty ? 'Repetir' : 'Repetir $attemptSuffix';

  // ── 注入上下文行 ──
  @override
  String get contextRecallLabel => 'Recuperação de contexto';
  @override
  String get contextInjectLabel => 'Injeção de contexto';

  // ── 命令卡 ──
  @override
  String get commandCardTitle => 'Comando';
  @override
  String get commandRunningStatus => 'A executar…';

  // ── workflow 运行卡 ──
  @override
  String get workflowCompletedStatus => 'Concluído';
  @override
  String get workflowCancelledStatus => 'Cancelado';
  @override
  String get workflowInterruptedStatus => 'Interrompido';
  @override
  String get workflowMemberDone => 'Concluído';
  @override
  String get workflowMemberCancelled => 'Cancelado';
  @override
  String workflowTitled(String name) => 'Fluxo de trabalho · $name';
  @override
  String get workflowDefaultPhase => 'Fase por omissão';
  @override
  String workflowPhaseHeader(String phase) => 'Fase $phase';
  @override
  String unknownEventLine(String type) => 'Evento desconhecido: $type';

  // ── 消息反馈(feedback) ──
  @override
  String get feedbackLoadFailed => 'Falha ao carregar os comentários';
  @override
  String noteTooLarge(int limit) =>
      'Nota demasiado longa (limite de $limit caracteres, note-too-large)';
  @override
  String get ratingFailed => 'Falha na avaliação';
  @override
  String get ratingWithdrawFailed => 'Falha ao retirar a avaliação';
  @override
  String get rateBeforeNoteError => 'Escolha 👍/👎 antes de guardar uma nota';
  @override
  String get helpfulTooltip => 'Útil';
  @override
  String get notHelpfulTooltip => 'Pouco útil';
  @override
  String get noteTooltip => 'Nota';
  @override
  String get feedbackNoteSheetTitle => 'Nota dos comentários da mensagem';
  @override
  String get currentRatingPositive => 'Avaliação atual: 👍 Útil';
  @override
  String get currentRatingNegative => 'Avaliação atual: 👎 Pouco útil';
  @override
  String get noteFieldHint => 'Nota adicional (opcional)';

  // ── goal 面板与技能菜单 ──
  @override
  String get goalPhaseActive => 'Em curso';
  @override
  String get goalPhasePaused => 'Em pausa';
  @override
  String get goalPhaseBlocked => 'Bloqueado';
  @override
  String get goalPhaseComplete => 'Concluído';
  @override
  String get goalPanelTitle => 'Objetivo';
  @override
  String goalRoundsStarted(int rounds) =>
      '$rounds ${rounds == 1 ? 'ronda' : 'rondas'} iniciadas';
  @override
  String get goalEditChip => 'Editar';
  @override
  String get goalPauseChip => 'Pausar';
  @override
  String get goalResumeChip => 'Retomar';
  @override
  String get goalCompleteChip => 'Concluir';
  @override
  String get skillSheetHeader =>
      'Competências (/name é enviado como prompt simples)';
  @override
  String skillCatalogLoadFailed(Object error) => 'Falha ao carregar: $error';

  // ── 图片附件视图与灯箱 ──
  @override
  String get viewFullImageSemantics => 'Ver imagem completa';
  @override
  String viewImageSemantics(int index) => 'Ver imagem $index';
  @override
  String get closePreviewSemantics => 'Fechar';
  @override
  String get imageRetryTapSemantics =>
      'Falha ao carregar a imagem; toque para tentar novamente';
  @override
  String get retryLoadTooltip => 'Tentar novamente o carregamento';

  // ── 会话行状态点 ──
  @override
  String get sessionDotIdle => 'Estado da sessão: inativa';
  @override
  String get sessionDotRunning => 'Estado da sessão: em execução';
  @override
  String get sessionDotUnread => 'Estado da sessão: mensagens não lidas';
  @override
  String get sessionDotNeedsInput => 'Estado da sessão: à espera de introdução';
  @override
  String get sessionDotError => 'Estado da sessão: erro';

  // ── markdown 内嵌图 ──
  @override
  String get markdownImageRetryPrompt =>
      'Falha ao carregar a imagem; toque para tentar novamente';
  @override
  String get imageAltPlaceholder => '[Imagem]';

  // ── 链接外开 ──
  @override
  String get unsupportedLinkMessage =>
      'Não é possível abrir este tipo de ligação';
  @override
  String get linkCopiedFallback =>
      'Não foi possível abrir a ligação; endereço copiado';

  // ── 文件查看器 ──
  @override
  String fileLoadFailed(Object error) => 'Falha ao carregar o ficheiro: $error';
  @override
  String get fileEmptyLabel => 'Ficheiro vazio';
  @override
  String get fileCopyTooltip => 'Copiar tudo';
  @override
  String get fileCopiedToast => 'Conteúdo do ficheiro copiado';
  @override
  String get fileReloadTooltip => 'Recarregar';
  @override
  String get fileLoadEarlier => 'Carregar anteriores';
  @override
  String get fileLoadMore => 'Carregar mais';
  @override
  String get fileEofLabel => 'Fim do ficheiro';

  // ── 图片拾取 ──
  @override
  String imagePickerOpenFailed(Object error) =>
      'Não foi possível abrir o seletor de imagens: $error';

  // ── 草稿图缩略图栏 ──
  @override
  String get previewImageSemantics => 'Pré-visualizar imagem';

  // ── 产出文件行 ──
  @override
  String deliverablesMore(int more) => '+$more ficheiros';
  // ── 一次性操作失败兜底(网络断开时的用户可见反馈)──
  @override
  String actionFailed(Object error) => 'Falha na operação: $error';

  @override
  String loadOlderFailed(Object error) =>
      'Falha ao carregar mensagens anteriores: $error';

  // ── 多选复制 ──
  @override
  String get selectMessagesTooltip => 'Selecionar mensagens';
  @override
  String selectedCount(int count) =>
      count == 1 ? '1 selecionada' : '$count selecionadas';
  @override
  String get copySelectedTooltip => 'Copiar seleção';
  @override
  String copySelectedDone(int count) =>
      count == 1 ? 'Copiou 1 mensagem' : 'Copiou $count mensagens';
  @override
  String get copySelectedEmpty => 'Não há conteúdo para copiar';
  @override
  String get cancelSelectionTooltip => 'Sair da seleção';

  // ── 会话标题栏 ──
  @override
  String get sessionActionsTooltip => 'Mais ações';

  // ── 上下文占用环 ──
  @override
  String contextUsedSemantics(int percent) => 'Contexto usado: $percent%';
  @override
  String get contextDetailTitle => 'Ocupação do contexto';
  @override
  String get contextSystemLabel => 'Prompt de sistema';
  @override
  String get contextToolsLabel => 'Ferramentas';
  @override
  String get contextMessagesLabel => 'Mensagens';
  @override
  String contextFigures(String used, String total) => '~$used / $total';

  @override
  String get connectionHostOfflineNotice => "Host offline (computador suspenso ou dsh web parado), a tentar novamente";

  @override
  String get connectionNetworkUnreachableNotice => "Não foi possível contactar o gateway; verifique a rede";

  @override
  String get connectionDirectUnreachableNotice => "A ligação direta LAN expirou; verifique Wi-Fi ou Tailscale";

  @override
  String get connectionLocalPluginMissingNotice => "Falta o plugin dsh-mobile no DSH local; instale-o para ligar";

  @override
  String get copyCommandAction => "Copiar comando";

  @override
  String exportSucceeded(String path) => 'Exportado para $path';

  @override
  String get copyPathAction => 'Copiar caminho';

  @override
  String get pendingSendQueued => 'Em fila (será enviado ao reconectar)';

  @override
  String get cancelPendingSend => 'Desfazer';
}
