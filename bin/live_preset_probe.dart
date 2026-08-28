// 活体探针:复现「切换创造模式 → agent-preset-invalid」。
// 用法: dart run bin/live_preset_probe.dart [presetId]
// 环境变量: DSH_BASE 覆盖目标宿主(默认 3080);DSH_TWICE=1 连做两轮
//   create+select —— 验证同一进程内第二个创造模式挂载是否被进程级单例拒绝。
import 'dart:convert';
import 'dart:io';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

const base = 'http://127.0.0.1:3080';

Future<void> main(List<String> args) async {
  final want = args.isNotEmpty ? args.first : 'cordis';
  final api = ApiClient(
    baseUri: Uri.parse(Platform.environment['DSH_BASE'] ?? base),
  );
  try {
    final roster = await api.call(
      RpcMethods.agentPresetList,
      <String, dynamic>{},
      parse: AgentPresetListValue.fromJson,
    );
    print('LIST ok presets=' + roster.presets.length.toString());
    for (final p in roster.presets) {
      print('  - ' + p.id +
          ' trust=' + p.trust.toString() +
          ' default=' + p.isDefault.toString() +
          (p.broken == null ? '' : ' BROKEN=' + p.broken.toString()) +
          (p.name == null ? '' : ' name=' + p.name!));
    }
    final rounds = Platform.environment['DSH_TWICE'] == '1' ? 2 : 1;
    for (var i = 0; i < rounds; i++) {
      await _round(api, want, i);
    }
  } finally {
    api.dispose();
  }
}

Future<void> _round(ApiClient api, String want, int i) async {
  final created = await api.call(
    RpcMethods.sessionCreate,
    <String, dynamic>{},
    parse: SessionCreateValue.fromJson,
  );
  print('CREATE[' + i.toString() + '] ok ' + created.sessionId);
  try {
    final selected = await api.call(
      RpcMethods.agentPresetSelect,
      <String, dynamic>{
        'sessionId': created.sessionId,
        'agentPreset': want,
      },
      parse: AgentPresetSelectValue.fromJson,
    );
    print('SELECT[' + i.toString() + '] ok -> ' + selected.agentPreset);
  } on RpcBusinessError catch (e) {
    print('SELECT[' + i.toString() + '] FAILED code=' + _codeOf(e.error));
    print('  message: ' + _messageOf(e.error));
    print('  details: ' + jsonEncode(_detailsOf(e.error)));
  }
}

String _codeOf(RpcError err) {
  final json = err.toJson();
  return (json['code'] as String?) ?? '?';
}

String _messageOf(RpcError err) {
  final json = err.toJson();
  return (json['message'] as String?) ?? '?';
}

Map<String, dynamic> _detailsOf(RpcError err) {
  final json = err.toJson();
  final d = json['details'];
  return d is Map<String, dynamic> ? d : <String, dynamic>{};
}
