import 'package:singleman/l10n/sections/settings.dart';

// pt 语言实现:settings 命名空间。欧洲葡语(pt-PT):Definições/Guardar/
// Eliminar/computador/ecrã/ficheiro/ligação;协议词 provider/
// danger-full-access/loopback 与命令样例原样保留。
class SettingsPt implements SettingsL10n {
  const SettingsPt();

  @override
  String get language => 'Idioma';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get refreshing => 'A atualizar…';

  @override
  String get refreshTooltip => 'Atualizar';

  @override
  String get sectionSession => 'Sessão';

  @override
  String get sectionConnection => 'Ligação';

  @override
  String get sectionAppearance => 'Aparência';

  @override
  String get sectionProviders => 'Fornecedores de modelos';

  @override
  String get sectionGeneral => 'Geral';

  @override
  String get noProviders => 'Nenhum fornecedor disponível';

  @override
  String reloadFailed(String detail) => 'Falha ao atualizar: $detail';

  @override
  String operationFailed(String detail) => 'Falha na operação: $detail';

  @override
  String get conflictReloaded =>
      'A configuração foi alterada noutro local; foi recarregada a versão mais recente';

  @override
  String get pickModel => 'Seleção de modelo';

  @override
  String get pickModelSubtitle =>
      'Escolha o modelo e o esforço de raciocínio para a sessão atual';

  @override
  String get startPairing => 'Iniciar emparelhamento';

  @override
  String get startPairingSubtitle =>
      'Gere um código de emparelhamento para se emparelhar com um computador com DSH';

  @override
  String get addHost => 'Adicionar anfitrião (emparelhar)';

  @override
  String get addHostSubtitle =>
      'Gere um código de emparelhamento para se emparelhar com outro computador com DSH';

  @override
  String get deviceNameTitle => 'Nome do dispositivo';

  @override
  String deviceNameWithValue(String value) => 'Nome do dispositivo · $value';

  @override
  String get deviceNameSubtitle =>
      'Nome mostrado ao computador durante o emparelhamento';

  @override
  String get connected => 'Ligado';

  @override
  String connectedWith(String machine) => 'Ligado · $machine';

  @override
  String get connectedSessionsAvailable => 'Ligado · sessões disponíveis';

  @override
  String get disconnected => 'Sem ligação';

  @override
  String disconnectedWith(String machine) => '$machine · sem ligação';

  @override
  String get reconnectingLost => 'Ligação perdida, a religar automaticamente';

  @override
  String get dshOnline => 'Serviço DSH online, sessões disponíveis';

  @override
  String get tapToSwitchHost => 'Toque para mudar para este anfitrião';

  @override
  String get reconnect => 'Religar';

  @override
  String get removeHost => 'Eliminar anfitrião';

  @override
  String removeHostActiveBody(String name) =>
      'Irá remover as credenciais de emparelhamento de «$name»; a ligação '
      'atual passará a outro anfitrião emparelhado. Esta ação não pode ser revertida.';

  @override
  String removeHostInactiveBody(String name) =>
      'Irá remover as credenciais de emparelhamento de «$name». '
      'Esta ação não pode ser revertida.';

  @override
  String get delete => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get routableBadge => 'Encaminhável';

  @override
  String get notConfigured => 'Não configurado';

  @override
  String get customBadge => 'Personalizado';

  @override
  String get defaultPermissionPreset =>
      'Predefinição de permissões por omissão';

  @override
  String permissionUpdatedTo(String preset) =>
      'Predefinição de permissões atualizada para $preset';

  @override
  String get notSet => 'Não definido';

  @override
  String get dangerConfirmTitle => 'Confirmação de risco: acesso total';

  @override
  String get dangerConfirmBody =>
      'O acesso total (danger-full-access) concede às ferramentas permissões '
      'ilimitadas sobre o sistema de ficheiros e a execução de comandos, afetando '
      'todas as sessões criadas a partir de então. Confirme que compreende e aceita '
      'este risco.';

  @override
  String get dangerConfirmAccept => 'Compreendo o risco, continuar';

  @override
  String get apiKeyRequired => 'Introduza uma chave de API';

  @override
  String get credentialRefMissing =>
      'Este fornecedor não tem referência de credenciais associada; '
      'não é possível escrever a chave';

  @override
  String get keySaved => 'Chave guardada';

  @override
  String get invalidBaseUrl => 'Introduza um URL HTTP ou HTTPS válido';

  @override
  String get baseUrlSaved => 'Base URL guardada';

  @override
  String get modelsUpdated => 'Lista de modelos atualizada';

  @override
  String get deleteProvider => 'Eliminar fornecedor';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null
        ? ', além da respetiva referência de credenciais $credentialRef'
        : '';
    return 'Irá eliminar a configuração de «$name»$refNote. '
        'Esta ação não pode ser revertida.';
  }

  @override
  String get deleted => 'Eliminado';

  @override
  String get apiKeyLabel => 'Chave de API';

  @override
  String get configuredBadge => 'Configurado';

  @override
  String get apiKeyHint =>
      'Introduza uma chave para substituir (só de escritura, nunca apresentada de forma legível)';

  @override
  String get showKeyTooltip => 'Mostrar chave';

  @override
  String get hideKeyTooltip => 'Ocultar chave';

  @override
  String get saving => 'A guardar…';

  @override
  String get saveKey => 'Guardar chave';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => 'Guardar Base URL';

  @override
  String get modelsLabel => 'Modelos';

  @override
  String get noModels => 'Ainda não há modelos';

  @override
  String get discovering => 'A obter…';

  @override
  String get discoverModelsAction => 'Obter modelos disponíveis';

  @override
  String discoverFailed(String detail) => 'Falha ao obter: $detail';

  @override
  String get discoveredEmpty =>
      'O pedido foi bem-sucedido, mas não foram encontrados modelos disponíveis';

  @override
  String get availableModelsLabel => 'Modelos disponíveis (marque e aplique)';

  @override
  String get applying => 'A aplicar…';

  @override
  String get applySelectedModels => 'Aplicar modelos selecionados';

  @override
  String get deleting => 'A eliminar…';

  @override
  String get providerKeyConfigured => 'Chave configurada';

  @override
  String get credentialsMissing => 'Credenciais em falta';

  @override
  String get credentialsNoRef => 'Sem referência de credenciais';

  @override
  String get semanticCredentialsConfigured => 'Credenciais configuradas';

  @override
  String get semanticCredentialsNone => 'Sem credenciais configuradas';

  @override
  String get readOnlyNotice =>
      'A configuração atual é só de leitura; pode consultá-la, mas não guardá-la nem eliminá-la.';

  @override
  String get privilegeNote =>
      'Os fornecedores e a configuração geral estão apenas disponíveis em ligações '
      'locais de computador (loopback) ou remotas autenticadas';

  @override
  String get retry => 'Repetir';

  @override
  String get connectHostTitle => 'Ligar ao anfitrião DSH';

  @override
  String get connectLanHelper =>
      'Anfitriões LAN requerem dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => 'Ligar';

  @override
  String get privilegeHiddenNote =>
      'Esta funcionalidade está apenas disponível em ligações locais de computador (loopback)';

  @override
  String loadFailed(String error) => 'Falha ao carregar: $error';

  @override
  String get unroutableWarning =>
      'O fornecedor atual não é encaminhável: os envios devolverão model-unavailable';

  @override
  String get reasoningEffortLabel => 'Esforço de raciocínio';

  @override
  String get selectModel => 'Escolher modelo';

  @override
  String get apply => 'Aplicar';

  @override
  String get deviceNameInvalid =>
      'O nome não pode estar vazio nem ser «localhost» (1-32 caracteres)';

  @override
  String get deviceNameFieldLabel => 'Nome do dispositivo';

  @override
  String get deviceNameHint => 'p. ex., iPhone-Escritório ou Android-Pixel8';

  @override
  String get save => 'Guardar';

  @override
  String get themeSaveFailedRestored =>
      'Falha ao guardar o tema; foi reposta a escolha anterior';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String themeSegmentSemantics(String label) => 'Tema $label';

  @override
  String get welcomeEyebrow => 'A sua bancada de trabalho de IA';

  @override
  String get welcomeTitle => 'Boas-vindas ao DshAPP';

  @override
  String get welcomeBody =>
      'O DshAPP é o cliente Flutter da GUI de computador do dsh, nas variantes de '
      'computador e móvel. A variante de computador oferece toda a capacidade de '
      'áreas de trabalho e definições; a móvel está otimizada para toque, com as '
      'ações frequentes a um toque. Ambas partilham as mesmas sessões e configuração.';

  @override
  List<String> get welcomeTags => const <String>[
    'Computador + móvel',
    'Sessões sincronizadas',
    'Otimizado para toque',
  ];

  @override
  String get connectStepEyebrow => 'Ligações claras e controladas';

  @override
  String get connectStepTitle => 'Formas de ligação';

  @override
  String get connectStepBody =>
      'As ligações locais (loopback) ou remotas autenticadas disponibilizam todas as '
      'definições, credenciais e configuração de modelos. As ligações LAN não '
      'autenticadas mantêm as capacidades essenciais de conversa, aprovações e fila; '
      'os painéis privilegiados ocultam-se automaticamente. Antes de ligar, confirme '
      'que confia no anfitrião.';

  @override
  List<String> get connectStepTags => const <String>[
    'Local · todas as capacidades',
    'Remota autenticada · todas as capacidades',
    'LAN · capacidades essenciais',
  ];

  @override
  String get readyEyebrow => 'Tudo pronto';

  @override
  String get readyTitle => 'Começar';

  @override
  String get readyBody =>
      'Crie ou escolha uma sessão para começar a conversar; mude de área de trabalho '
      'na barra lateral e aceda às Definições quando quiser, no fundo da barra '
      'lateral, para ajustar aparência, ligação e modelos. Aproveite!';

  @override
  List<String> get readyTags => const <String>[
    'Escolher uma sessão',
    'Mudar de área de trabalho',
    'Ajustar a qualquer momento',
  ];

  @override
  String get onboardingBack => 'Anterior';

  @override
  String get onboardingNext => 'Seguinte';

  @override
  String get onboardingFinish => 'Concluído';

  @override
  String get attentionTitle => 'Requer a sua atenção';

  @override
  String get attentionEmpty => 'Nada pendente';

  @override
  String get attendLater => 'Mais tarde';

  @override
  String get awaitingApprovalAndAnswer => 'À espera de aprovação e resposta';

  @override
  String get awaitingApproval => 'À espera de aprovação';

  @override
  String get awaitingAnswer => 'À espera de resposta';

  @override
  String get todoPanelTitle => 'Tarefas';

  @override
  String todoDone(int n) => n == 1 ? '$n concluída' : '$n concluídas';

  @override
  String todoInProgress(int n) => '$n em curso';

  @override
  String todoPending(int n) => n == 1 ? '$n pendente' : '$n pendentes';

  @override
  String get todoSummaryEmpty => '0 itens';

  @override
  String statsTurnsSteps(int turns, int steps) =>
      '${_count(turns, 'rodada')} · ${_count(steps, 'passo')}';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => 'Ferramentas $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT médio $duration';

  @override
  String statsCacheHit(int percent) => 'acerto de cache $percent%';

  @override
  String statsTokensIO(String input, String output) =>
      'entrada $input · saída $output';

  @override
  String get chooseDirectory => 'Escolher diretório';

  @override
  String get closeTooltip => 'Fechar';

  @override
  String get homeCrumb => 'Início';

  @override
  String get showHiddenEntries => 'Mostrar itens ocultos';

  @override
  String get folderNameHint => 'Nome da nova pasta';

  @override
  String get createFolder => 'Criar';

  @override
  String get chooseThisDirectory => 'Utilizar este diretório';

  @override
  String get directoryEmpty => 'Este diretório está vazio';

  /// `1 rodada` / `3 rodadas` 简单复数。
  static String _count(int n, String unit) =>
      n == 1 ? '$n $unit' : '$n ${unit}s';
  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => 'Incluir raciocínio e ferramentas';
  @override
  String get selectAuxiliarySubtitle =>
      'Quando ativado, a seleção pode incluir o processo de raciocínio e o texto das chamadas de ferramentas';

  // ---- visualização de etapas de trabalho ----
  @override
  String get transcriptViewTitle => 'Detalhes do trabalho';

  @override
  String get transcriptViewSubtitle =>
      'Escolha quantos detalhes mostrar das chamadas de ferramentas';

  @override
  String get transcriptModeCompact => 'Compacto';

  @override
  String get transcriptModeStandard => 'Padrão';

  @override
  String get transcriptModeDetailed => 'Detalhado';

  @override
  String get transcriptModeVerbose => 'Tudo expandido';
}
