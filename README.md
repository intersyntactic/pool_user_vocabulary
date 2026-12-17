# is_trajectory_os_user_vocabulary

The OS users assigned to the programs that make up a trajectory, each named
for the agency whose stack the box runs.

## Agency

An `Agency` is lower-case letters and digits, starting with a letter, at
most 8 long, such as `hart` or `enspyr`. It holds no hyphen, so a name
splits after its agency one way only. `Agency.parse` returns null for
anything else. Every user's name starts with its agency, except `root`,
which can't be renamed.

## Loop users and suits

On a box that runs many trajectories, infra makes numbered users ahead of
time, numbered from 1 to 999:

- `NumberedLoopUser`, `<agency>-loop-<n>`: the agent loop runs as it. It
  holds no sign-in and owns no files.
- `NumberedSuit`, `<agency>-suit-<n>`: the programs a trajectory starts run
  as it. Only a numbered suit is wiped between trajectories.

On a box one person owns and trusts the agent with entirely, there are no
numbered users, and `OneUser.root` is both:

- `OneUser`, always `root`. It is a `LoopUser` and a `Suit` at once, and
  is never wiped: it holds the box's sign-ins.

`LoopUser` and `Suit` are sealed, so a switch over either covers both
cases, and code that must never touch root (a wipe) takes `NumberedSuit`.

## Drivers

Each suit has a program driver and a file driver, each running as its own
OS user, which this package names so that no other package joins the
strings by hand:

- `ProgramDriverUser`, `<agency>-program-driver-suit-<n>`, or
  `<agency>-program-driver-root` for root's.
- `FileDriverUser`, `<agency>-file-driver-suit-<n>`, or
  `<agency>-file-driver-root` for root's.

`ProgramDriverUser.of(suit)` takes a numbered suit's own agency;
`ProgramDriverUser.ofRoot(agency)` takes the one-user box's.

## Names

The longest name, `<agency>-program-driver-suit-999` with an 8-letter
agency, is 32 characters, the most Linux's `useradd` allows.

Build a numbered user with `of(agency, n)`, which returns null for a number
outside 1 to 999, and read one back with `parse`, which returns null for
anything that isn't exactly its name. A name with no agency, such as
`loop-3`, parses as nothing. On the wire each is its `name` as a JSON
string. deck_chief writes the loop user and the suit in a trajectory's
`assigned` entry; the airlock and the drivers read them back.

It holds types and does nothing, and depends on nothing but `dart:core`.
