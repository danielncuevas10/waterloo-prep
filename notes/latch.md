## What an inferred latch is:
Memory element created by accident when an `always_comb` leaves a signal unassigned, so it keeps its old value instead of updating a new one.

## Why it is almost always a bug
You probably didn't want to store anything, so it holds old values causes unexpected bugs and warnings.

## The two ways to prevent it, a default assignment at the top of the block, or an else on every if
- Setting a default at the top, giving the output a starting value on the first line inside a `always_comb`.
- Adding an else everywhere, so every `if` has an `else`, so no case is left out.