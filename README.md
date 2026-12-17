# is_trajectory_os_user_vocabulary

The OS users a trajectory is handed: the loop user its agent loop runs as,
and the suit its programs and file driver run as. Each is one of two cases.

On a box that runs many trajectories, infra makes numbered users ahead of
time:

- `NumberedLoopUser`, `loop-<n>`: the agent loop runs as it. It holds no
  sign-in and owns no files.
- `NumberedSuit`, `suit-<n>`: the identity the trajectory wears. Only a
  numbered suit is wiped between trajectories.

On a box one person owns and trusts the agent with entirely, there are no
numbered users, and `OneUser.root` is both:

- `OneUser`, always `root`. It is a `LoopUser` and a `Suit` at once, and
  is never wiped: it holds the box's sign-ins.

`LoopUser` and `Suit` are sealed, so a switch over either covers both
cases, and code that must never touch root (a wipe) takes `NumberedSuit`.

Each is read with `parse`, which returns null for anything else.
`LoopUser.parse` and `Suit.parse` take a numbered name (`loop` or `suit`, a
hyphen and a number from 1 with no leading zero) or `root`;
`NumberedLoopUser.parse`, `NumberedSuit.parse` and `OneUser.parse` take only
their own case. On the wire each is its `name` as a JSON string. deck_chief
writes both in a trajectory's `assigned` entry; the airlock and the drivers
read them back.

It holds types and does nothing, and depends on nothing but `dart:core`.
