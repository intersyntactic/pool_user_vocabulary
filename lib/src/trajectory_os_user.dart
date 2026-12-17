// The OS users deck_chief assigns to the programs that make up a trajectory:
// on a box with numbered users, a loop user and a suit infra made ahead of
// time, named for the agency whose stack the box runs; on a one-user box,
// root as both. deck_chief names them in a trajectory's `assigned` entry; the
// airlock and the drivers read them back.

/// The agency whose stack a box runs, written at the front of every numbered
/// user's name: lower-case letters and digits, starting with a letter, at
/// most [maxLength] long.
///
/// It holds no hyphen, so a name splits after its agency one way only, and
/// its length bound keeps every name built from it within Linux's 32
/// characters.
final class Agency {
  const Agency._(this.name);

  /// The agency as it is written in a user's name.
  final String name;

  /// The longest agency: the longest name built from one,
  /// `<agency>-program-driver-suit-999`, is 24 characters more, and Linux
  /// caps a user's name at 32.
  static const maxLength = 8;

  static final _rule = RegExp('^[a-z][a-z0-9]{0,${maxLength - 1}}\$');

  /// [s] as an agency; null unless it is lower-case letters and digits,
  /// starting with a letter, at most [maxLength] long.
  static Agency? parse(String s) => _rule.hasMatch(s) ? Agency._(s) : null;

  @override
  bool operator ==(Object other) => other is Agency && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => name;
}

/// The OS user a trajectory's agent loop runs as: a
/// [NumberedLoopUser], or the [OneUser] on a box that has no numbered users.
sealed class LoopUser {
  /// The OS user's name.
  String get name;

  /// [s] as a loop user: `<agency>-loop-<n>`, or `root`; null for anything
  /// else.
  static LoopUser? parse(String s) =>
      OneUser.parse(s) ?? NumberedLoopUser.parse(s);
}

/// The OS user the programs a trajectory starts run as, whose file driver
/// carries out the file grants that name it. A [NumberedSuit], or the
/// [OneUser] on a box that has no numbered users.
sealed class Suit {
  /// The OS user's name.
  String get name;

  /// [s] as a suit: `<agency>-suit-<n>`, or `root`; null for anything else.
  static Suit? parse(String s) => OneUser.parse(s) ?? NumberedSuit.parse(s);
}

/// The loop user `<agency>-loop-<n>`, one per running loop. It holds no
/// sign-in and owns no files.
final class NumberedLoopUser extends _Numbered implements LoopUser {
  NumberedLoopUser._(super.agency, super.n);

  /// [agency]'s loop user [n]; null unless [n] is from 1 to
  /// [_Numbered.maxNumber].
  static NumberedLoopUser? of(Agency agency, int n) =>
      _Numbered._inRange(n) ? NumberedLoopUser._(agency, n) : null;

  /// [s] as a numbered loop user; null unless it is `<agency>-loop-<n>`.
  static NumberedLoopUser? parse(String s) => switch (_numbered(_loop, s)) {
    (:final agency, :final n)? => NumberedLoopUser._(agency, n),
    null => null,
  };

  @override
  String get name => '${agency.name}-$_loop-$n';
}

/// The suit `<agency>-suit-<n>`. Only a numbered suit is wiped between
/// trajectories: its processes killed and its home emptied.
final class NumberedSuit extends _Numbered implements Suit {
  NumberedSuit._(super.agency, super.n);

  /// [agency]'s suit [n]; null unless [n] is from 1 to
  /// [_Numbered.maxNumber].
  static NumberedSuit? of(Agency agency, int n) =>
      _Numbered._inRange(n) ? NumberedSuit._(agency, n) : null;

  /// [s] as a numbered suit; null unless it is `<agency>-suit-<n>`.
  static NumberedSuit? parse(String s) => switch (_numbered(_suit, s)) {
    (:final agency, :final n)? => NumberedSuit._(agency, n),
    null => null,
  };

  @override
  String get name => '${agency.name}-$_suit-$n';
}

/// `root`, the one user of a box that one person owns and trusts the agent
/// with entirely: the loop user and the suit at once, so the agent loop and
/// the programs of every trajectory run as it. It holds the box's sign-ins,
/// so it is never wiped. It has no agency: root can't be renamed. Its
/// drivers do: see [ProgramDriverUser.ofRoot].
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

/// The OS user a suit's program driver runs as:
/// `<agency>-program-driver-suit-<n>` for a numbered suit, and
/// `<agency>-program-driver-root` for root.
final class ProgramDriverUser extends _DriverUser {
  const ProgramDriverUser._(super.agency, super.suit);

  /// The program driver of [suit], in [suit]'s agency.
  ProgramDriverUser.of(NumberedSuit suit) : this._(suit.agency, suit);

  /// The program driver of root, on a one-user box running [agency]'s stack.
  const ProgramDriverUser.ofRoot(Agency agency) : this._(agency, OneUser.root);

  /// [s] as a program driver's user; null for anything else.
  static ProgramDriverUser? parse(String s) => switch (_driven(_program, s)) {
    (:final agency, :final suit)? => ProgramDriverUser._(agency, suit),
    null => null,
  };

  @override
  String get _role => _program;
}

/// The OS user a suit's file driver runs as, carrying out the file grants
/// that name the suit: `<agency>-file-driver-suit-<n>` for a numbered suit,
/// and `<agency>-file-driver-root` for root.
final class FileDriverUser extends _DriverUser {
  const FileDriverUser._(super.agency, super.suit);

  /// The file driver of [suit], in [suit]'s agency.
  FileDriverUser.of(NumberedSuit suit) : this._(suit.agency, suit);

  /// The file driver of root, on a one-user box running [agency]'s stack.
  const FileDriverUser.ofRoot(Agency agency) : this._(agency, OneUser.root);

  /// [s] as a file driver's user; null for anything else.
  static FileDriverUser? parse(String s) => switch (_driven(_file, s)) {
    (:final agency, :final suit)? => FileDriverUser._(agency, suit),
    null => null,
  };

  @override
  String get _role => _file;
}

sealed class _DriverUser {
  const _DriverUser(this.agency, this.suit);

  /// The agency whose stack this driver's box runs: a numbered suit's own,
  /// or the one-user box's.
  final Agency agency;

  /// The suit this driver serves.
  final Suit suit;

  String get _role;

  /// The OS user's name.
  String get name =>
      '${agency.name}-$_role-driver-${switch (suit) {
        NumberedSuit(:final n) => '$_suit-$n',
        OneUser(:final name) => name,
      }}';

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is _DriverUser &&
      other.agency == agency &&
      other.suit == suit;

  @override
  int get hashCode => Object.hash(runtimeType, agency, suit);

  @override
  String toString() => name;
}

const _program = 'program';
const _file = 'file';

/// [s] as the user of a [role] driver: its agency and the suit it serves;
/// null when [s] is no such user.
({Agency agency, Suit suit})? _driven(String role, String s) {
  final (agency, rest) = _afterAgency(s) ?? (null, '');
  if (agency == null || !rest.startsWith('$role-driver-')) return null;
  final served = rest.substring(role.length + '-driver-'.length);
  if (served == OneUser.root.name) return (agency: agency, suit: OneUser.root);
  return switch (_number(_suit, served)) {
    final n? => (agency: agency, suit: NumberedSuit._(agency, n)),
    null => null,
  };
}

const _loop = 'loop';
const _suit = 'suit';

sealed class _Numbered {
  _Numbered(this.agency, this.n);

  /// The agency whose stack this user's box runs.
  final Agency agency;

  /// The user's number, from 1 to [maxNumber].
  final int n;

  /// The highest number: three digits, which with [Agency.maxLength] keeps
  /// every name within Linux's 32 characters.
  static const maxNumber = 999;

  static bool _inRange(int n) => n >= 1 && n <= maxNumber;

  String get name;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is _Numbered &&
      other.agency == agency &&
      other.n == n;

  @override
  int get hashCode => Object.hash(runtimeType, agency, n);

  @override
  String toString() => name;
}

final _digits = RegExp(r'^[1-9][0-9]{0,2}$');

/// [s] split after its agency: the agency and what follows the hyphen; null
/// unless [s] starts with an agency and a hyphen.
(Agency, String)? _afterAgency(String s) {
  final hyphen = s.indexOf('-');
  if (hyphen < 0) return null;
  return switch (Agency.parse(s.substring(0, hyphen))) {
    final agency? => (agency, s.substring(hyphen + 1)),
    null => null,
  };
}

/// [s] as `<role>-<n>`: n, from 1 to [_Numbered.maxNumber]; null otherwise.
int? _number(String role, String s) {
  if (!s.startsWith('$role-')) return null;
  final digits = s.substring(role.length + 1);
  return _digits.hasMatch(digits) ? int.parse(digits) : null;
}

/// [s] as `<agency>-<role>-<n>`; null unless it is exactly that.
({Agency agency, int n})? _numbered(String role, String s) {
  final (agency, rest) = _afterAgency(s) ?? (null, '');
  if (agency == null) return null;
  return switch (_number(role, rest)) {
    final n? => (agency: agency, n: n),
    null => null,
  };
}
