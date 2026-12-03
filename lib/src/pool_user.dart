// The OS users loop_launcher hands a trajectory: on a pooled box, one from
// each pool infra made ahead of time; on a one-user box, root as both.
// loop_launcher names them in a trajectory's `assigned` entry; the airlock
// and the drivers read them back.

/// The OS user a trajectory's agent loop runs as: a [PooledLoopUser], or
/// the [OneUser] on a box that has no pools.
sealed class LoopUser {
  /// The OS user's name.
  String get name;

  /// [s] as a loop user: `loop-<n>` with n from 1, or `root`; null for
  /// anything else.
  static LoopUser? parse(String s) =>
      OneUser.parse(s) ?? PooledLoopUser.parse(s);
}

/// The identity one trajectory wears: its programs run as it, and its file
/// driver carries out the file grants that name it. A [PooledSuit], or the
/// [OneUser] on a box that has no pools.
sealed class Suit {
  /// The OS user's name.
  String get name;

  /// [s] as a suit: `suit-<n>` with n from 1, or `root`; null for anything
  /// else.
  static Suit? parse(String s) => OneUser.parse(s) ?? PooledSuit.parse(s);
}

/// A user from the loop pool, `loop-<n>`, one per running loop. It holds no
/// sign-in and owns no files.
final class PooledLoopUser extends _Numbered implements LoopUser {
  PooledLoopUser._(super.n);

  /// [s] as a pooled loop user; null unless it is `loop-<n>`, n from 1.
  static PooledLoopUser? parse(String s) => switch (_numbered('loop', s)) {
    final n? => PooledLoopUser._(n),
    null => null,
  };

  @override
  String get name => 'loop-$n';
}

/// A user from the suit pool, `suit-<n>`. Only a pooled suit is wiped
/// between trajectories: its processes killed and its home emptied.
final class PooledSuit extends _Numbered implements Suit {
  PooledSuit._(super.n);

  /// [s] as a pooled suit; null unless it is `suit-<n>`, n from 1.
  static PooledSuit? parse(String s) => switch (_numbered('suit', s)) {
    final n? => PooledSuit._(n),
    null => null,
  };

  @override
  String get name => 'suit-$n';
}

/// `root`, the one user of a box that one person owns and trusts the agent
/// with entirely: both the loop user and the suit of every trajectory. It
/// holds the box's sign-ins, so it is never wiped.
final class OneUser implements LoopUser, Suit {
  const OneUser._();

  /// The one user, `root`.
  static const root = OneUser._();

  /// [s] as the one user; null unless it is `root`.
  static OneUser? parse(String s) => s == root.name ? root : null;

  @override
  String get name => 'root';

  @override
  String toString() => name;
}

sealed class _Numbered {
  _Numbered(this.n);

  final int n;

  String get name;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType && other is _Numbered && other.n == n;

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
