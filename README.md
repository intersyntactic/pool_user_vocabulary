# is_pool_user_vocabulary

The OS users a trajectory is handed: the loop user its agent loop runs as,
and the suit its programs and file driver run as. Each is one of two cases.

On a pooled box, infra makes two pools of users ahead of time:

- `PooledLoopUser`, `loop-<n>`: the agent loop runs as it. It holds no
  sign-in and owns no files.
- `PooledSuit`, `suit-<n>`: the identity the trajectory wears. Only a
  pooled suit is wiped between trajectories.

On a box one person owns and trusts the agent with entirely, there are no
pools, and `OneUser.root` is both:

- `OneUser`, always `root`. It is a `LoopUser` and a `Suit` at once, and
  is never wiped: it holds the box's sign-ins.

`LoopUser` and `Suit` are sealed, so a switch over either covers both
cases, and code that must never touch root (a wipe) takes `PooledSuit`.

Each is read with `parse`, which returns null for anything else.
`LoopUser.parse` and `Suit.parse` take a pooled name (the pool's prefix, a hyphen and a
number from 1 with no leading zero) or `root`; `PooledLoopUser.parse`,
`PooledSuit.parse` and `OneUser.parse` take only their own case. On the
wire each is its `name` as a JSON string. loop_launcher writes both in a
trajectory's `assigned` entry; the airlock and the drivers read them back.

It holds types and does nothing, and depends on nothing but `dart:core`.
