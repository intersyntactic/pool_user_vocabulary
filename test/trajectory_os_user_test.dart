import 'package:is_trajectory_os_user_vocabulary/is_trajectory_os_user_vocabulary.dart';
import 'package:test/test.dart';

void main() {
  final enspyr = Agency.parse('enspyr')!;
  final hart = Agency.parse('hart')!;

  test('an agency is lower-case letters and digits, from a letter', () {
    expect(Agency.parse('enspyr')?.name, 'enspyr');
    expect(Agency.parse('hart2')?.name, 'hart2');
    expect(Agency.parse('abcdefgh')?.name, 'abcdefgh');
    for (final s in [
      '',
      '2hart',
      'Hart',
      'en-spyr',
      'en_spyr',
      'hart ',
      'hart\n',
      // One longer than Agency.maxLength.
      'abcdefghi',
    ]) {
      expect(Agency.parse(s), isNull, reason: s);
    }
  });

  test('a numbered user is read back from its name, with its agency', () {
    expect(LoopUser.parse('enspyr-loop-7'), isA<NumberedLoopUser>());
    expect(LoopUser.parse('enspyr-loop-7')?.name, 'enspyr-loop-7');
    expect(Suit.parse('hart-suit-1'), isA<NumberedSuit>());
    expect(Suit.parse('hart-suit-1')?.name, 'hart-suit-1');

    final suit = NumberedSuit.parse('hart-suit-12')!;
    expect(suit.agency, hart);
    expect(suit.n, 12);
    expect(NumberedLoopUser.parse('enspyr-loop-999')?.agency, enspyr);
  });

  test('a numbered user built from its agency and number', () {
    expect(NumberedLoopUser.of(hart, 3)?.name, 'hart-loop-3');
    expect(NumberedSuit.of(enspyr, 999)?.name, 'enspyr-suit-999');
    expect(NumberedSuit.of(enspyr, 2), Suit.parse('enspyr-suit-2'));
    expect(NumberedLoopUser.of(hart, 0), isNull);
    expect(NumberedLoopUser.of(hart, 1000), isNull);
    expect(NumberedSuit.of(hart, -1), isNull);
  });

  test('root is the one user, as loop user and as suit', () {
    expect(LoopUser.parse('root'), same(OneUser.root));
    expect(Suit.parse('root'), same(OneUser.root));
    expect(OneUser.parse('root'), same(OneUser.root));
    expect(OneUser.root.name, 'root');
  });

  test('root is never a numbered user', () {
    expect(NumberedLoopUser.parse('root'), isNull);
    expect(NumberedSuit.parse('root'), isNull);
    expect(OneUser.parse('hart-suit-1'), isNull);
  });

  test('anything else is null, never a throw', () {
    for (final s in [
      // A name with no agency is no user.
      'loop-3',
      'enspyr-loop-0',
      'enspyr-loop-07',
      'enspyr-loop-1000',
      'enspyr-loop-',
      'enspyr-loop-1\n',
      'enspyr-suit-3',
      'Enspyr-loop-3',
      'en-spyr-loop-3',
      'abcdefghi-loop-3',
      '-loop-3',
      'enspyr--loop-3',
      'enspyr-loop',
      'Root',
      'root\n',
      ' root',
      '',
      'enspyr-loop-99999999999999999999',
    ]) {
      expect(LoopUser.parse(s), isNull, reason: s);
    }
    expect(Suit.parse('suit-3'), isNull);
    expect(Suit.parse('hart-loop-3'), isNull);
  });

  test('users differ by role, agency and number', () {
    expect(Suit.parse('hart-suit-3'), Suit.parse('hart-suit-3'));
    expect(Suit.parse('hart-suit-3'), isNot(LoopUser.parse('hart-loop-3')));
    expect(Suit.parse('hart-suit-3'), isNot(Suit.parse('enspyr-suit-3')));
    expect(Suit.parse('hart-suit-3'), isNot(Suit.parse('hart-suit-4')));
  });

  test('every suit is numbered or the one user', () {
    String kind(Suit suit) => switch (suit) {
      NumberedSuit() => 'numbered',
      OneUser() => 'one',
    };
    expect(kind(Suit.parse('enspyr-suit-2')!), 'numbered');
    expect(kind(OneUser.root), 'one');
  });

  group('driver users', driverUsers);
}

void driverUsers() {
  final hart = Agency.parse('hart')!;
  final enspyr = Agency.parse('enspyr')!;

  test('a driver user is its agency, its role, then its suit', () {
    final suit = NumberedSuit.of(hart, 2)!;
    expect(ProgramDriverUser.of(suit).name, 'hart-program-driver-suit-2');
    expect(FileDriverUser.of(suit).name, 'hart-file-driver-suit-2');
    expect(ProgramDriverUser.ofRoot(enspyr).name, 'enspyr-program-driver-root');
    expect(FileDriverUser.ofRoot(enspyr).name, 'enspyr-file-driver-root');
  });

  test('a driver user is read back to its agency and suit', () {
    final suit = NumberedSuit.of(hart, 2)!;
    for (final user in [
      ProgramDriverUser.of(suit),
      ProgramDriverUser.ofRoot(enspyr),
    ]) {
      expect(ProgramDriverUser.parse(user.name), user);
    }
    for (final user in [FileDriverUser.of(suit), FileDriverUser.ofRoot(hart)]) {
      expect(FileDriverUser.parse(user.name), user);
    }
    expect(ProgramDriverUser.parse('hart-program-driver-suit-2')?.suit, suit);
    expect(
      FileDriverUser.parse('enspyr-file-driver-root')?.suit,
      same(OneUser.root),
    );
    expect(FileDriverUser.parse('enspyr-file-driver-root')?.agency, enspyr);
  });

  test("root's drivers differ by agency", () {
    expect(
      ProgramDriverUser.ofRoot(hart),
      isNot(ProgramDriverUser.ofRoot(enspyr)),
    );
  });

  test('one role\'s driver user is never the other\'s, nor a suit', () {
    expect(FileDriverUser.parse('hart-program-driver-suit-2'), isNull);
    expect(ProgramDriverUser.parse('hart-file-driver-root'), isNull);
    expect(Suit.parse('hart-program-driver-suit-2'), isNull);
    expect(ProgramDriverUser.ofRoot(hart), isNot(FileDriverUser.ofRoot(hart)));
    for (final s in [
      // No agency: no plain driver names.
      'program-driver-suit-2',
      'program-driver-root',
      'program-driver-hart-suit-2',
      'hart-program-driver-loop-2',
      'hart-program-driver-suit-1000',
      'hart-program-driver-suit-02',
      'hart-program-driver-',
      'hart-driver-suit-2',
      'hart-program-driver-root\n',
      'hart-program-driver-Root',
    ]) {
      expect(ProgramDriverUser.parse(s), isNull, reason: s);
    }
  });

  test('the longest driver user is within Linux\'s 32 characters', () {
    final longest = Agency.parse('a' * Agency.maxLength)!;
    final suit = NumberedSuit.of(longest, 999)!;
    expect(ProgramDriverUser.of(suit).name.length, 32);
  });
}
