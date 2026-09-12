// 活体探针:Agent Teams Remote API 全链(dsh 0.1.5 experimental)。
// 纯 connection 层(无 dart:ui),dart run 直接可跑:
//   dart run tool/live_team_probe.dart [base]
//
// 链路:铸 cookie → session/create → agentTeams/view(Lead roster)→
// createTask → view 对账 → updateTask complete(revision 推进)→
// 陈旧 revision 的 CAS 冲突 → delete 墓碑 → view 复原。
// 全部为业务信封 {ok,value}|{ok:false,error};404 = 宿主未装
// agent-team profile(degraded,探针如实报告不炸)。
import 'dart:async';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

Future<dynamic> _call(ApiClient api, String method, Map<String, dynamic> payload) {
  return api.callValue<dynamic>(method, payload, parse: (v) => v);
}

String _jsonOf(Object? value) => value is Map ? value.toString() : '$value';

/// RpcError 是 sealed 生成类:人类可读信息在 toJson() 里。
String _describe(Object e) {
  if (e is RpcBusinessError) return e.error.toJson().toString();
  return e.toString();
}

Future<void> main(List<String> args) async {
  final base = args.isNotEmpty ? args.first : 'http://127.0.0.1:3080';
  final uri = Uri.parse(base);
  final auth = HostAuth(baseUri: uri);
  final api = ApiClient(baseUri: uri, hostAuth: auth);

  await auth.ensure();
  print('cookie minted: ${auth.hasCookie}');

  // 0) 新建一个会话当 Lead(空 cwd = 未分组;探针产物只有一个 blank 会话)。
  String? sessionId;
  for (final payload in const [
    <String, dynamic>{'cwd': '/tmp'},
    <String, dynamic>{},
  ]) {
    try {
      final created = await _call(api, RpcMethods.sessionCreate, payload);
      sessionId = created['sessionId'] as String?;
      print('create ok: $sessionId (payload $payload)');
      break;
    } on RpcBusinessError catch (e) {
      print('create rejected (${e.error.toJson()}): payload $payload');
    } on Object catch (e) {
      print('create FAILED: ${_describe(e)}');
    }
  }
  if (sessionId == null) return;

  // 1) view:未 spawn 前 roster 应只有 Lead 行。
  try {
    final view = await _call(api, 'agentTeams/view', <String, dynamic>{
      'args': <String, dynamic>{'agentId': sessionId},
    });
    final members = view['members'] as List? ?? const [];
    final tasks = view['tasks'] as List? ?? const [];
    print('view ok: ${members.length} member(s), ${tasks.length} task(s)');
    for (final m in members) {
      print('  member: ${m['name']} role=${m['role']} status=${m['status']}');
    }
    if (members.isEmpty) {
      print('UNEXPECTED: roster 无 Lead 行');
      return;
    }
  } on CarrierError catch (e) {
    if (e.httpStatus == 404) {
      print('DEGRADED: agentTeams/view 404 —— 宿主未装 '
          'dsh-experimental-agent-team-profile(App 入口隐藏即此路径)');
      return;
    }
    print('view FAILED: ${_describe(e)}');
    return;
  } on Object catch (e) {
    print('view FAILED: ${_describe(e)}');
    return;
  }

  // 2) createTask → revision 1。
  final created2 = await _call(api, 'agentTeams/createTask', <String, dynamic>{
    'args': <String, dynamic>{
      'agentId': sessionId,
      'request': <String, dynamic>{
        'subject': 'live probe task',
        'description': 'created by live_team_probe',
        'blockedBy': <String>[],
        'writeScopes': <String>['tmp/'],
      },
    },
  });
  if (created2 is! Map || created2['ok'] != true) {
    print('createTask FAILED: ${_jsonOf(created2)}');
    return;
  }
  final task = created2['value'] as Map;
  final taskId = task['id'] as String;
  final revision = (task['revision'] as num).toInt();
  print('createTask ok: $taskId revision=$revision '
      'status=${task['status']} ready=${task['ready']}');

  // 3) view 对账:任务出现在板上。
  final view2 = await _call(api, 'agentTeams/view', <String, dynamic>{
    'args': <String, dynamic>{'agentId': sessionId},
  });
  final tasks2 = (view2['tasks'] as List? ?? const [])
      .whereType<Map>()
      .toList();
  print('view2 ok: ${tasks2.length} task(s) '
      '(contains $taskId: ${tasks2.any((t) => t['id'] == taskId)})');

  // 4) updateTask claim(pending → in_progress,面板以 Lead 权威领取)
  // → complete(revision 推进 + 状态翻转)。服务端状态机:pending 不能
  // 直接 complete(活体实测 team-rejected)。
  Future<dynamic> updateTaskAt(int expectedRev, String action) {
    return _call(api, 'agentTeams/updateTask', <String, dynamic>{
      'args': <String, dynamic>{
        'agentId': sessionId,
        'request': <String, dynamic>{
          'taskId': taskId,
          'expectedRevision': expectedRev,
          'action': action,
        },
      },
    });
  }

  final claimed = await updateTaskAt(revision, 'claim');
  if (claimed is! Map || claimed['ok'] != true) {
    print('updateTask claim FAILED: ${_jsonOf(claimed)}');
    return;
  }
  final claimedRev = (claimed['value']['revision'] as num).toInt();
  print('updateTask claim ok: revision=$claimedRev '
      'status=${claimed['value']['status']} '
      'ownerName=${claimed['value']['ownerName']}');
  final done = await updateTaskAt(claimedRev, 'complete');
  if (done is! Map || done['ok'] != true) {
    print('updateTask complete FAILED: ${_jsonOf(done)}');
    return;
  }
  print('updateTask complete ok: revision=${done['value']['revision']} '
      'status=${done['value']['status']}');

  // 5) 陈旧 revision → 业务冲突(非载波错误)。
  final stale = await _call(api, 'agentTeams/updateTask', <String, dynamic>{
    'args': <String, dynamic>{
      'agentId': sessionId,
      'request': <String, dynamic>{
        'taskId': taskId,
        'expectedRevision': revision, // 已过时
        'action': 'reopen',
      },
    },
  });
  final staleOk = stale is Map && stale['ok'] == false;
  final staleCode = staleOk ? (stale['error'] as Map)['code'] : '?';
  print('stale CAS → ok=false code=$staleCode '
      '(期望 team-task-conflict)');

  // 6) delete 墓碑 → view 复原。
  final deleted = await _call(api, 'agentTeams/updateTask', <String, dynamic>{
    'args': <String, dynamic>{
      'agentId': sessionId,
      'request': <String, dynamic>{
        'taskId': taskId,
        'expectedRevision': (done['value']['revision'] as num).toInt(),
        'action': 'delete',
      },
    },
  });
  print('delete ok: ${deleted is Map && deleted['ok'] == true}');
  final view3 = await _call(api, 'agentTeams/view', <String, dynamic>{
    'args': <String, dynamic>{'agentId': sessionId},
  });
  print('view3 ok: ${(view3['tasks'] as List? ?? const []).length} task(s) '
      '(期望 0:墓碑不出现在板上)');

  print('probe done. session=$sessionId (blank 会话留在宿主,可手动归档)');
  auth.dispose();
  api.dispose();
}
