// 活体探针:复刻手机 App「新建对话 → 选择工作模式」的完整调用链。
// 纯 connection 层(无 dart:ui),dart run 直接可跑:
//   dart run tool/live_preset_picker_probe.dart [base]
import 'dart:async';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

Future<void> main(List<String> args) async {
  final base = args.isNotEmpty ? args.first : 'http://127.0.0.1:3080';
  final uri = Uri.parse(base);
  final auth = HostAuth(baseUri: uri);
  final api = ApiClient(baseUri: uri, hostAuth: auth);

  // 1) 铸 cookie(与 App 相同的 ensure 语义)。
  await auth.ensure();
  print('cookie minted: ${auth.hasCookie}');

  // 2) agentPresets/list(选择器打开动作)。
  try {
    final roster = await api.call<AgentPresetListValue>(
      RpcMethods.agentPresetList,
      <String, dynamic>{},
      parse: AgentPresetListValue.fromJson,
    );
    print('list ok: ${roster.presets.length} presets '
        '(${[for (final p in roster.presets) p.id].join(',')})');
  } on Object catch (e) {
    print('list FAILED: $e');
  }

  // 3) session/create(新建对话)。
  String? sessionId;
  try {
    final created = await api.call<Map<String, dynamic>>(
      RpcMethods.sessionCreate,
      <String, dynamic>{'cwd': '/tmp'},
      parse: (v) => v,
    );
    sessionId = created['sessionId'] as String?;
    print('create ok: $sessionId (preset ${created['agentPreset']})');
  } on Object catch (e) {
    print('create FAILED: $e');
  }
  if (sessionId == null) return;

  // 4) agentPresets/select(选择动作;逐个 preset 试)。
  for (final preset in const ['cordis', 'standard', 'ptc']) {
    try {
      final v = await api.call<AgentPresetSelectValue>(
        RpcMethods.agentPresetSelect,
        <String, dynamic>{'sessionId': sessionId, 'agentPreset': preset},
        parse: AgentPresetSelectValue.fromJson,
      );
      print('select $preset ok: ${v.agentPreset}');
    } on Object catch (e) {
      print('select $preset FAILED: $e');
    }
  }
  auth.dispose();
  api.dispose();
}
