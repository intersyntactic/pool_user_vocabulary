# is_pool_user_vocabulary

Renamed to
[is_trajectory_os_user_vocabulary](https://pub.dev/packages/is_trajectory_os_user_vocabulary).
Use that package in new code.

This one exports its types, so a `Suit` or `LoopUser` is one type under
either package name, and packages can move to the new name in any order.
`PooledLoopUser` and `PooledSuit` are the former names of `NumberedLoopUser`
and `NumberedSuit`.
