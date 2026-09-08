import 'package:singleman/l10n/sections/cordis.dart';

// pt 语言实现:cordis 命名空间。欧洲葡语(pt-PT):utilizador/À espera de/
// competências;协议词 @pluginId、/name 样例原样保留。
class CordisPt implements CordisL10n {
  const CordisPt();

  @override
  String get pluginsTitle => 'Plugins';

  @override
  String runningCountShort(int count) => '$count em execução';

  @override
  String get pendingApprovalChip => 'Pendente de aprovação';

  @override
  String get approvalRunAction => 'Executar';

  @override
  String get approvalUpdateAction => 'Atualizar';

  @override
  String approvalLine(String pluginId, String action) =>
      '$pluginId · $action pede a sua aprovação';

  @override
  String get declineAction => 'Rejeitar';

  @override
  String get trustAndApprove => 'Confiar e aprovar';

  @override
  String get approveAction => 'Aprovar';

  @override
  String headerCounts(int approvals, int running) =>
      '$approvals pendentes · $running em execução';

  @override
  String get refreshTooltip => 'Atualizar';

  @override
  String get fetchFailedFallback => 'Falha ao obter';

  @override
  String get sectionThisSession => 'Esta sessão';

  @override
  String get sectionOtherSessions => 'Outras sessões';

  @override
  String get sectionAllPlugins => 'Todos os plugins';

  @override
  String sessionOwnerLine(String shortId) => 'Sessão $shortId';

  @override
  String get emptyInventory => 'Sem plugins dinâmicos neste anfitrião';

  @override
  String get runAction => 'Executar';

  @override
  String get updateAction => 'Atualizar';

  @override
  String get stopAction => 'Parar';

  @override
  String get removePluginTitle => 'Eliminar plugin';

  @override
  String removePluginBody(String pluginId, int versionCount) =>
      'Elimina $pluginId e todas as suas '
          '${versionCount == 1 ? '1 versão' : '$versionCount versões'}. '
          'Esta ação não pode ser revertida.';

  @override
  String get removeAction => 'Eliminar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String approvalToast(String name) => 'O plugin «$name» pede aprovação';

  @override
  String get viewAction => 'Ver';

  @override
  String subagentsTotal(int count) =>
      count == 1 ? '$count subagente' : '$count subagentes';

  @override
  String subagentsRunning(int count, int running) =>
      '${count == 1 ? '$count subagente' : '$count subagentes'}, '
          '$running em execução';

  @override
  String get catalogTitle => 'Subagentes';

  @override
  String get parentUnavailableBanner =>
      'A sessão pai terminou; os subagentes são só de leitura e não podem continuar';

  @override
  String get refreshFailedNote =>
      'Falha ao atualizar o catálogo — a mostrar abaixo o último conteúdo conhecido';

  @override
  String get loadingSubagentsRow => 'A carregar subagentes…';

  @override
  String get emptySubagentsRow => 'Sem subagentes';

  @override
  String diagnosticLine(Object reason) => 'Diagnóstico ($reason)';

  @override
  String get diagnosticUnavailableSubtitle =>
      'Este subagente não está disponível';

  @override
  String get modeContinuable => 'Continuável';

  @override
  String get modeOneShot => 'Execução única';

  @override
  String get statusRunning => 'Em execução';

  @override
  String get collapseBranchTooltip => 'Recolher';

  @override
  String get expandBranchTooltip => 'Expandir ramificações';

  @override
  String get sentToast => 'Enviado';

  @override
  String get interruptRequestedToast => 'Interrupção pedida';

  @override
  String get loadOlderButton => 'Carregar anteriores';

  @override
  String partialEventsError(String error) =>
      'Alguns eventos não foram carregados: $error';

  @override
  String get noEventsYet => 'Este subagente ainda não tem eventos';

  @override
  String get viewRawEventsButton => 'Ver eventos brutos';

  @override
  String get rawEventsTitle => 'Eventos brutos';

  @override
  String get closeTooltip => 'Fechar';

  @override
  String get emptyEventText => '(sem conteúdo de texto)';

  @override
  String truncatedEventText(int total) =>
      '…(truncado; $total caracteres no total)';

  @override
  String get roleUser => 'Utilizador';

  @override
  String get roleAssistant => 'Assistente';

  @override
  String get retryAction => 'Repetir';

  @override
  String get composerRunningDisabled =>
      'O subagente está em execução — a introdução está desativada';

  @override
  String get interruptingLabel => 'A interromper…';

  @override
  String get oneShotEndedNote =>
      'Registo de execução única; terminou e não pode continuar';

  @override
  String get parentGoneNote =>
      'A sessão pai não está disponível; não é possível continuar este subagente';

  @override
  String get continueInputHint => 'Mensagem de continuação…';

  @override
  String get sendAction => 'Enviar';

  @override
  String get menuTitleCommandsSkills => 'Comandos e Competências';

  @override
  String get menuTitleAll => 'Comandos, Competências e Plugins';

  @override
  String get searchCommandsSkillsHint =>
      'Pesquisar comandos ou competências';

  @override
  String get searchAllHint =>
      'Pesquisar comandos, competências ou plugins';

  @override
  String loadFailedMessage(String? detail) =>
      'Falha ao carregar: ${detail ?? 'erro desconhecido'}';

  @override
  String get groupCommandsHeader => 'Comandos';

  @override
  String get groupSkillsHeader => 'Competências';

  @override
  String get groupPluginsHeader => 'Plugins';

  @override
  String get emptyNoCommands =>
      'Nenhum comando ou competência disponível';

  @override
  String get emptyNoMatches => 'Sem correspondências';

  @override
  String inputHintSuffix(String hint) => 'Entrada: $hint';

  @override
  String get degradedAgentBusy =>
      'Esta sessão não disponibiliza comandos (sessão de subagente)';

  @override
  String get degradedCatalogPrefix =>
      'Falha ao carregar o catálogo de comandos';

  @override
  String get approvalRespondFailed =>
      'Falha ao processar a aprovação. Tente novamente';

  @override
  String get approvalCardTitle => 'Pedido de aprovação';

  @override
  String get processingLabel => 'A processar…';

  @override
  String get allowOnceAction => 'Permitir uma vez';

  @override
  String get questionFormTitle => 'Pergunta do agente';

  @override
  String get laterAction => 'Mais tarde';

  @override
  String get submitAction => 'Enviar';

  @override
  String get customAnswerHint =>
      'Acrescente uma resposta personalizada (opcional)';

  @override
  String queueDockTitle(int count) => 'Mensagens em fila ($count)';

  @override
  String get removeItemTooltip => 'Remover';

  @override
  String get steerTooltip => 'Enviar como intervenção';

  @override
  String get steerDisabledTooltip =>
      'A intervenção só está disponível durante a execução';

  @override
  String get previewEmptyMessage => '(corpo da mensagem vazio)';

  @override
  String get previewNonTextMessage => '(mensagem não textual)';
  @override
  String get degradedSkills => 'Falha ao carregar o catálogo de competências; apenas comandos';

}
