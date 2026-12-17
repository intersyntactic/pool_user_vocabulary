# Changelog

## 0.4.0

- Every name starts with an agency: `<agency>-loop-<n>`, `<agency>-suit-<n>`.
  `Agency.parse` takes lower-case letters and digits from a letter, at most
  8 long, and the numbered users carry their `agency`. Breaking: a name
  with no agency, such as `loop-3`, no longer parses.
- Numbered users run from 1 to 999, and are built with
  `NumberedLoopUser.of` and `NumberedSuit.of`, so the longest name stays
  within Linux's 32 characters.
- `ProgramDriverUser` and `FileDriverUser` name the users of a suit's
  drivers: `<agency>-program-driver-suit-<n>`, and
  `<agency>-program-driver-root` for root's on a one-user box.

## 0.3.0

- Renamed from is_pool_user_vocabulary, with `PooledLoopUser` now
  `NumberedLoopUser` and `PooledSuit` now `NumberedSuit`. The names on the
  wire (`loop-<n>`, `suit-<n>`, `root`) are unchanged.

## 0.2.0

- `LoopUser` and `Suit` are sealed, each a pooled case (`PooledLoopUser`,
  `PooledSuit`) or `OneUser.root`, which is both: a box with no pools runs
  everything as root. `LoopUser.parse` and `Suit.parse` now also accept
  `root`. Breaking: the number `n` lives on the pooled cases only.

## 0.1.0

- `LoopUser` and `Suit`, moved from is_airlock_api so that a vocabulary
  can name a suit: is_file_request_vocabulary's file grants name the suit
  whose driver carries them out.
