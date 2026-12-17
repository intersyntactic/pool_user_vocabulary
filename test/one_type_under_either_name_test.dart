import 'package:is_pool_user_vocabulary/is_pool_user_vocabulary.dart' as former;
import 'package:is_trajectory_os_user_vocabulary/is_trajectory_os_user_vocabulary.dart';
import 'package:test/test.dart';

void main() {
  test('each type is the same under either package name', () {
    expect(former.LoopUser, same(LoopUser));
    expect(former.Suit, same(Suit));
    expect(former.OneUser, same(OneUser));
    expect(former.PooledLoopUser, same(NumberedLoopUser));
    expect(former.PooledSuit, same(NumberedSuit));
  });
}
