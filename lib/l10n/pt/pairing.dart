import 'package:singleman/l10n/sections/pairing.dart';

// pt 语言实现:pairing 命名空间。欧洲葡语(pt-PT):emparelhamento/
// palavra-passe/câmara/digitalizar → 扫码用「ler QR」惯例;「移动接入」
// 译为 «Acesso Móvel»;品牌 DshAPP/DSH、pair.sh 与邮箱原样保留。
class PairingPt implements PairingL10n {
  const PairingPt();

  @override
  String get title => 'Emparelhamento';

  @override
  String get heroSemantics =>
      'Ilustração de um telefone ligado em segurança a um computador';

  @override
  String get chooseMethodHint =>
      'Ligue-se a um computador com DSH — escolha um dos métodos';

  @override
  String get scanPairRecommended => 'Ler QR para emparelhar (recomendado)';

  @override
  String get pasteInviteRecommended =>
      'Colar convite para emparelhar (recomendado)';

  @override
  String get scanInviteHint =>
      'Leia o código QR da janela «Acesso Móvel» do Mac — o endereço do gateway '
      'vem com o código; o endereço escrito abaixo não é utilizado';

  @override
  String get pasteInviteHint =>
      'Cole a ligação de convite copiada da janela «Acesso Móvel» do Mac — o endereço '
      'do gateway vem com o convite; o endereço escrito abaixo não é utilizado';

  @override
  String get orManualPairing => 'Ou emparelhar manualmente';

  @override
  String detectedInviteHint(String target) => 'Convite detetado · $target';

  @override
  String get detectedInviteAction => 'Ligar';

  @override
  String get gatewayLabel => 'Endereço do gateway (emparelhamento manual)';

  @override
  String get gatewayHelper =>
      'Introduza o endereço do gateway → gere um código de emparelhamento → '
      'escreva-o na janela «Acesso Móvel» do Mac; um código nu de 10 dígitos '
      'também emparelha contra este endereço';

  @override
  String deviceNameLabel(String name) => 'Este dispositivo · $name';

  @override
  String get localDeviceName => 'Este dispositivo';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin não contém um convite de emparelhamento válido'
      '(leia o código QR de «Acesso Móvel» do dsh web; ou leia-o com a câmara do '
      'sistema, toque em «Copiar» na página de destino e cole aqui)';

  @override
  String get scanOrigin => 'Conteúdo lido';

  @override
  String get clipboardOrigin => 'Conteúdo da área de transferência';

  @override
  String get directConnectTitle => "Direta";

  @override
  String directConnectHint(String label) =>
      'Ligação direta a $label (mesma LAN / Tailscale, sem gateway de retransmissão)';

  @override
  String get directConnectAction => "Ligação direta";

  @override
  String directConnectFailed(String detail) =>
      'Falha na ligação direta: $detail';

  @override
  String get badAddressFormat =>
      'Formato de endereço inválido — apenas http:// ou https:// é suportado';

  @override
  String pairStartFailed(String detail) =>
      'Falha ao iniciar o emparelhamento: $detail';

  @override
  String pollFailed(String message) => 'Falha na sondagem: $message';

  @override
  String get codeAlreadyUsed =>
      'Este código de emparelhamento já foi utilizado. Comece de novo';

  @override
  String tokenExpiredNotice(String date) =>
      'O seu token de emparelhamento expirou em $date. Emparelhe novamente ao ler o código QR';

  @override
  String get tokenRejectedNotice =>
      'Este emparelhamento deixou de ser válido (token rejeitado pelo gateway). Emparelhe novamente';

  @override
  String get codeExpired =>
      'Este código de emparelhamento expirou. Comece de novo';

  @override
  String confirmFailed(String detail) =>
      'Falha ao confirmar o emparelhamento: $detail';

  @override
  String selfCode(String code) => 'O seu código $code';

  @override
  String get waitingNoInvite =>
      'Escreva este código em «Acesso Móvel» do dsh web no seu Mac '
      '(ou no terminal, pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'O convite lido de $label está pronto (gateway $authority); '
      'o Mac aceitará automaticamente:';

  @override
  String get codeValidDuration => 'Válido durante 10 minutos';

  @override
  String get waitingForHost => 'À espera que o computador aceite…';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get pickMatchingHostCode =>
      'Escolha o código de anfitrião igual ao mostrado no terminal do seu Mac';

  @override
  String anchoredHostCode(String formatted) =>
      'O Mac ao qual se vai ligar deve mostrar o código de anfitrião $formatted';

  @override
  String inviteOfferHint(String label) =>
      'De $label — o cartão verde é o Mac que leu';

  @override
  String get verifyMatchGuidance =>
      'Os códigos coincidem com o que o seu Mac de destino mostra → toque no ícone ✓ '
      'desse cartão para confirmar';

  @override
  String get verifyMismatchWarning =>
      'Apareceu um código que não corresponde → possível ligação maliciosa: o seu '
      'servidor gateway pode estar comprometido. Não o selecione';

  @override
  String get scanMatchedBadge => 'QR correspondente';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Túnel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'A confirmar o emparelhamento…';

  @override
  String get switchPairedHost => 'Mudar para um anfitrião emparelhado';

  @override
  String get tapToSwitchHost => 'Toque para mudar para este anfitrião';

  @override
  String get generatePairingCode => 'Gerar código de emparelhamento';

  @override
  String get qrScanTitle => 'Ler código para emparelhar';

  @override
  String get aimAtQrHint =>
      'Aponte para o código QR do «Acesso Móvel» no dsh web do seu Mac';

  @override
  String get torchOffTooltip => 'Desligar lanterna';

  @override
  String get torchOnTooltip => 'Ligar lanterna';

  @override
  String get pasteFromClipboard => 'Colar da área de transferência';

  @override
  String get cameraDeniedMessage =>
      'Autorização da câmara recusada.\nAutorize o acesso da DshAPP à câmara nas '
      'Definições do sistema e tente novamente, ou leia o código com a câmara do '
      'sistema, toque em «Copiar» na página de destino e regresse aqui para colar.';

  @override
  String cameraUnavailable(String code) =>
      'Câmara indisponível ($code).\nPode tentar novamente ou colar o convite da '
      'área de transferência.';

  @override
  String get retryAction => 'Repetir';

  @override
  String get communityDisclaimer =>
      'Esta aplicação é uma versão comunitária, sem qualquer ligação direta com o '
      'DeepSeek Harness oficial; existe apenas para facilitar, em dispositivos '
      'HarmonyOS, o acesso móvel ao DeepSeek Harness do seu anfitrião.';

  @override
  List<String> get summaryPoints => const <String>[
    'Ferramenta de controlo de terminal, para programadores, do DeepSeek Harness (dsh)',
    'Não recolhe quaisquer dados — sem contas, sem publicidade, sem estatísticas, sem rastreio',
    'Não fornece serviços de backend nem de LLM; os serviços são prestados pelo anfitrião a que se liga',
    'A ligação à rede só começa depois de tocar em «Aceitar»; os destinos são configurados integralmente por si',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. Como recolhemos e utilizamos a informação', <String>[
      'O DshAPP não recolhe informações pessoais: sem sistema de contas, sem '
          'recolha de identificadores do dispositivo, sem SDK de estatística/'
          'publicidade/rastreio, sem relatórios de falhas.',
      'O conteúdo das suas sessões com o anfitrião trafega apenas entre o seu '
          'dispositivo e o anfitrião por si configurado; nós não participamos nem '
          'temos visibilidade sobre ele.',
    ]),
    PolicySection('2. Como os serviços são prestados', <String>[
      'Esta aplicação é uma ferramenta de controlo de terminal da ferramenta de '
          'programação DeepSeek Harness (dsh); por si só não presta serviços de '
          'backend nem de LLM.',
      'Todos os serviços são prestados pelo backend ao qual se liga (como '
          'programador) e pelo DeepSeek Harness.',
    ]),
    PolicySection('3. Dados locais e armazenamento', <String>[
      'A aplicação guarda apenas neste dispositivo: credenciais de emparelhamento '
          '(token do dispositivo), nome do dispositivo e preferências de interface; '
          'a desinstalação elimina tudo.',
      'O nome do dispositivo só é enviado ao seu próprio gateway durante o '
          'emparelhamento/ligação, para a lista de «dispositivos emparelhados» do '
          'lado do anfitrião.',
    ]),
    PolicySection('4. Permissões do sistema', <String>[
      'Permissão de rede: liga ao anfitrião e ao gateway que configurar, '
          'transportando sessões e comandos de controlo.',
      'Permissão de câmara (Android/iOS/OHOS móvel): apenas para ler códigos QR de '
          'emparelhamento; não tira fotografias nem grava vídeo. Recusá-la não afeta '
          'outras funcionalidades — continuam disponíveis a introdução manual e o '
          'emparelhamento pela área de transferência. A versão de computador nunca '
          'pede acesso à câmara.',
    ]),
    PolicySection('5. Os seus direitos', <String>[
      'Pode revogar permissões a qualquer momento nas Definições do sistema; '
          'desinstalar a aplicação elimina todos os dados locais; se discordar desta '
          'política, pode sair da aplicação a qualquer momento.',
    ]),
    PolicySection('6. Atualizações da política e contactos', <String>[
      'Quando esta política mudar substancialmente, voltaremos a pedir o seu '
          'consentimento dentro da aplicação.',
      'Para dúvidas ou para exercer os seus direitos sobre dados, contacte: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Recusar e sair?';

  @override
  String get declinedDialogBody =>
      'O DshAPP não pode ser utilizado sem aceitar a Política de Privacidade. Se tiver '
      'dúvidas sobre algum ponto, toque em «Repensar» ou contacte-nos por correio '
      'eletrónico.';

  @override
  String get declineReconsider => 'Repensar';

  @override
  String get declineAndExit => 'Recusar e sair';

  @override
  String fullPolicyLine(String url) => 'Política de Privacidade completa: $url';

  @override
  String get declineAction => 'Recusar';

  @override
  String get agreeAndContinue => 'Aceitar e continuar';

  @override
  String get welcomeTitle => 'Boas-vindas ao DshAPP';

  @override
  String get welcomeSubtitle =>
      'Leia e aceite a Política de Privacidade antes de utilizar a aplicação';
}
