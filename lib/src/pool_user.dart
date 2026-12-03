// The OS users loop_launcher hands out, one from each pool, made ahead of
// time on the box by infra. loop_launcher names them in a trajectory's
// `assigned` entry; the airlock and the drivers read them back.

/// A user from the loop pool, `loop-<n>`: a trajectory's agent loop runs
/// as it, one per running loop. It holds no sign-in and owns no files.
final class LoopUser extends _PoolUser {
  LoopUser._(super.n);

  /// [s] as a loop user; null unless it is `loop-<n>`, n from 1.
  static LoopUser? parse(String s) => switch (_numbered('loop', s)) {
    final n? => LoopUser._(n),
    null => null,
  };

  @override
  String get name => 'loop-$n';
}

/// A user from the suit pool, `suit-<n>`: the identity one trajectory
/// wears. The loop's programs run as it, and its file driver carries out
/// the file grants that name it.
final class Suit extends _PoolUser {
  Suit._(super.n);

  /// [s] as a suit; null unless it is `suit-<n>`, n from 1.
  static Suit? parse(String s) => switch (_numbered('suit', s)) {
    final n? => Suit._(n),
    null => null,
  };

  @override
  String get name => 'suit-$n';
}

sealed class _PoolUser {
  _PoolUser(this.n);

  final int n;

  /// The OS user's name.
  String get name;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType && other is _PoolUser && other.n == n;

  @override
  int get hashCode => Object.hash(runtimeType, n);

  @override
  String toString() => name;
}

final _digits = RegExp(r'^[1-9][0-9]*$');

int? _numbered(String prefix, String s) {
  if (!s.startsWith('$prefix-')) return null;
  final rest = s.substring(prefix.length + 1);
  // tryParse: a run of digits too long for an int is no pool user either.
  return _digits.hasMatch(rest) ? int.tryParse(rest) : null;
}
