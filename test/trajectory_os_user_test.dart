import 'package:is_trajectory_os_user_vocabulary/is_trajectory_os_user_vocabulary.dart';
import 'package:test/test.dart';

void main() {
  test('a numbered user is read back from its name', () {
    expect(LoopUser.parse('loop-7')?.name, 'loop-7');
    expect(Suit.parse('suit-1')?.name, 'suit-1');
    expect(LoopUser.parse('loop-7'), isA<NumberedLoopUser>());
    expect(Suit.parse('suit-1'), isA<NumberedSuit>());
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
    expect(OneUser.parse('suit-1'), isNull);
  });

  test('anything else is null, never a throw', () {
    for (final s in [
      'loop-0',
      'loop-07',
      'loop-',
      'loop-1\n',
      'suit-3',
      'Root',
      'root\n',
      ' root',
      '',
      // Matches the digits, but is too long for an int.
      'loop-99999999999999999999',
    ]) {
      expect(LoopUser.parse(s), isNull, reason: s);
    }
    expect(Suit.parse('suit-99999999999999999999'), isNull);
    expect(Suit.parse('loop-3'), isNull);
  });

  test('a suit and a loop user with the same number are not equal', () {
    expect(Suit.parse('suit-3'), Suit.parse('suit-3'));
    expect(Suit.parse('suit-3'), isNot(LoopUser.parse('loop-3')));
  });

  test('every suit is numbered or the one user', () {
    String kind(Suit suit) => switch (suit) {
      NumberedSuit() => 'numbered',
      OneUser() => 'one',
    };
    expect(kind(Suit.parse('suit-2')!), 'numbered');
    expect(kind(OneUser.root), 'one');
  });
}
