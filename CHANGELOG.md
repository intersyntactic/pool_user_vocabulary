# Changelog

## 0.2.0

- `LoopUser` and `Suit` are sealed, each a pooled case (`PooledLoopUser`,
  `PooledSuit`) or `OneUser.root`, which is both: a box with no pools runs
  everything as root. `LoopUser.parse` and `Suit.parse` now also accept
  `root`. Breaking: the number `n` lives on the pooled cases only.

## 0.1.0

- `LoopUser` and `Suit`, moved from is_airlock_api so that a vocabulary
  can name a suit: is_file_request_vocabulary's file grants name the suit
  whose driver carries them out.
