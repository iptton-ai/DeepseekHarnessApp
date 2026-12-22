// Worktree 投影派生测试(dsh 0.3.0 experimental worktree):
// - worktree 投影 = [{worktree:{path,branch,baseCommit,repositoryRoot},owned}],
//   workingDirectory = 当前目录,forgeWorktree = forge 面板创建的检出(带
//   from);三者来自 session/projections 与 follow/control 投影帧(零 RPC);
// - 「当前在工作树内」= workingDirectory 命中已记录检出(相等或子目录);
// - 检出线 base = forge from(仅当 forge 检出就是当前检出)→ 基准提交缩写;
// - 解析全防御:畸形条目跳过、缺键视同未记录。
import 'package:flutter_test/flutter_test.dart';

import 'package:singleman/sessions/worktree_store.dart';

Map<String, dynamic> _checkout(
  String path, {
  String branch = 'feat-x',
  String baseCommit = '0123456789abcdef0123456789abcdef01234567',
  bool? owned,
}) =>
    <String, dynamic>{
      'worktree': <String, dynamic>{
        'path': path,
        'branch': branch,
        'baseCommit': baseCommit,
        'repositoryRoot': '/repo',
      },
      if (owned != null) 'owned': owned,
    };

void main() {
  group('Worktree 投影派生(sessionCheckoutOf)', () {
    test('空/缺席投影 → 无证据、无检出、不在工作树', () {
      expect(sessionCheckoutOf(null).hasEvidence, isFalse);
      final empty = sessionCheckoutOf(<String, dynamic>{});
      expect(empty.hasEvidence, isFalse);
      expect(empty.inWorktree, isFalse);
      expect(empty.checkouts, isEmpty);
      expect(empty.currentBase, isNull);
    });

    test('检出数组解析:全字段 + owned 缺省 true + 畸形条目跳过', () {
      final state = sessionCheckoutOf(<String, dynamic>{
        'worktree': <dynamic>[
          _checkout('/repo/.agents/worktrees/feat-x'),
          _checkout('/repo/.agents/worktrees/inherited',
              branch: 'old', owned: false),
          // 畸形:缺 branch / 非 Map / worktree 不是对象。
          <String, dynamic>{
            'worktree': <String, dynamic>{'path': '/x'},
            'owned': true,
          },
          'garbage',
          <String, dynamic>{'owned': true},
        ],
      });
      expect(state.checkouts, hasLength(2));
      expect(state.checkouts[0].path, '/repo/.agents/worktrees/feat-x');
      expect(state.checkouts[0].branch, 'feat-x');
      expect(state.checkouts[0].owned, isTrue, reason: 'owned 缺省 true');
      expect(state.checkouts[0].repositoryRoot, '/repo');
      expect(state.checkouts[1].owned, isFalse);
      expect(state.checkouts[1].baseCommitShort, '0123456');
      expect(state.hasEvidence, isTrue);
    });

    test('workingDirectory 命中检出(相等 / 子目录 / 最长前缀)→ inWorktree', () {
      const wt = '/repo/.agents/worktrees/feat-x';
      const nested = '/repo/.agents/worktrees/feat-x/deep/sub';
      final base = <String, dynamic>{
        'worktree': <dynamic>[_checkout(wt), _checkout('$wt/deep', branch: 'deep')],
      };
      // 相等。
      expect(
          sessionCheckoutOf(<String, dynamic>{...base, 'workingDirectory': wt})
              .currentBranch,
          'feat-x');
      // 子目录仍在该工作树内。
      final sub = sessionCheckoutOf(
          <String, dynamic>{...base, 'workingDirectory': '$wt/packages/app'});
      expect(sub.inWorktree, isTrue);
      expect(sub.currentBranch, 'feat-x');
      // 最长前缀:更内层的检出胜出。
      expect(
          sessionCheckoutOf(<String, dynamic>{
            ...base,
            'workingDirectory': nested,
          }).currentBranch,
          'deep');
      // 不在任一检出内(仅前缀相似不算)。
      final out = sessionCheckoutOf(<String, dynamic>{
        ...base,
        'workingDirectory': '/repo',
      });
      expect(out.inWorktree, isFalse);
      expect(out.hasEvidence, isTrue, reason: '有检出记录即有证据');
      // workingDirectory 非字符串/空 = 未记录。
      expect(
          sessionCheckoutOf(<String, dynamic>{
            ...base,
            'workingDirectory': 42,
          }).workingDirectory,
          isNull);
      expect(
          sessionCheckoutOf(<String, dynamic>{
            ...base,
            'workingDirectory': '',
          }).inWorktree,
          isFalse);
    });

    test('检出线 base:forge from 仅当 forge 检出就是当前检出,否则基准提交缩写',
        () {
      const wt = '/repo/.agents/worktrees/feat-x';
      const other = '/repo/.agents/worktrees/other';
      Map<String, dynamic> forge(String path, String? from) =>
          <String, dynamic>{
            'forgeWorktree': <String, dynamic>{
              'path': path,
              'branch': 'feat-x',
              'from': from,
              'baseCommit': '0123456789abcdef0123456789abcdef01234567',
              'repositoryRoot': '/repo',
            },
          };
      // forge 检出 = 当前检出 → base = from(基准分支名)。
      expect(
        sessionCheckoutOf(<String, dynamic>{
          'worktree': <dynamic>[_checkout(wt)],
          'workingDirectory': wt,
          ...forge(wt, 'main'),
        }).currentBase,
        'main',
      );
      // from 为 null(从源检出 HEAD 起)→ 基准提交缩写。
      expect(
        sessionCheckoutOf(<String, dynamic>{
          'worktree': <dynamic>[_checkout(wt)],
          'workingDirectory': wt,
          ...forge(wt, null),
        }).currentBase,
        '0123456',
      );
      // forge 检出不是当前检出 → 不串台,仍用当前检出的基准提交缩写。
      expect(
        sessionCheckoutOf(<String, dynamic>{
          'worktree': <dynamic>[_checkout(wt)],
          'workingDirectory': wt,
          ...forge(other, 'main'),
        }).currentBase,
        '0123456',
      );
      // 无 forge 投影:纯 create_worktree 检出 → 基准提交缩写。
      expect(
        sessionCheckoutOf(<String, dynamic>{
          'worktree': <dynamic>[_checkout(wt)],
          'workingDirectory': wt,
        }).currentBase,
        '0123456',
      );
    });

    test('路径归一:反斜杠与尾斜杠不干扰命中', () {
      const wt = 'C:\\repo\\wt\\';
      final state = sessionCheckoutOf(<String, dynamic>{
        'worktree': <dynamic>[
          _checkout(wt, baseCommit: 'abc'),
        ],
        'workingDirectory': 'C:/repo/wt/sub',
      });
      expect(state.inWorktree, isTrue);
      expect(state.currentBase, 'abc');
    });

    test('仅有 workingDirectory(项目目录)→ 有证据但不在工作树', () {
      final state = sessionCheckoutOf(<String, dynamic>{
        'workingDirectory': '/repo',
      });
      expect(state.hasEvidence, isTrue);
      expect(state.inWorktree, isFalse);
      expect(state.currentBase, isNull);
    });
  });
}
