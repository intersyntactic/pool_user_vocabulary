# is_pool_user_vocabulary

The OS users a trajectory is handed, one from each pool that infra makes
ahead of time on the box:

- `LoopUser`, `loop-<n>`: the agent loop runs as it. It holds no sign-in
  and owns no files.
- `Suit`, `suit-<n>`: the identity the trajectory wears. The loop's
  programs run as it, and its file driver carries out the file grants that
  name it.

Each is read with `parse`, which returns null for anything that is not
the pool's prefix, a hyphen and a number from 1 with no leading zero. On
the wire each is its `name` as a JSON string. loop_launcher writes both in
a trajectory's `assigned` entry; the airlock and the drivers read them
back.

It holds types and does nothing, and depends on nothing but `dart:core`.
