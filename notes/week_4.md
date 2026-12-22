# Week 4 Recap & Key Q&A

## What Was Built & Practiced
- **8-bit register (`reg8`) & shift registers:** Practiced clocked sequential logic (`always_ff @(posedge clk)`), synchronous reset, and why non-blocking assignments (`<=`) matter in sequential blocks.
- **2-stage synchronizer (`sync2`):** Studied two flip-flops in series (`f1` and `f2`) for handling asynchronous / external signals and built testbench checks around 2-clock latency.
- **Queues & FIFOs (`tiny_queue`):** Started with a 2-slot shift queue (`slot0` / `slot1`), added `count`, `empty`, and `full`, introduced `pop` and `do_push` / `do_pop` guards, and transitioned to a pointer-based 2-slot queue using `mem`, `write_slot`, and `read_slot`.
- **Verification & waveforms:** Used self-checking testbenches (`check_bit`, `check_val`, `errors` counter, `step()` task) with Icarus Verilog (`iverilog` / `vvp`) and `.vcd` waveform inspection in GTKWave.

---

## Key Takeaways & Important Things
- **Two flip-flops in a chain (`sync2`) are standard practice:** Putting two flip-flops back-to-back gives the first flip-flop (`f1`) a full clock cycle to settle before the second flip-flop (`f2`) samples it, and creates a 2-clock delay before a change reaches the output.
- **`always_ff` vs. continuous `assign`:** `always_ff @(posedge clk)` updates flip-flops on rising clock edges using `<=`. Continuous `assign` statements outside `always_ff` act as wires/combinational logic (such as `empty = (count == 0)`, `full = (count == DEPTH)`, and `dout = mem[read_slot]`).
- **Pointers scale better than shifting slots:** Shifting `slot0`/`slot1` works for tiny queues, while `write_slot` and `read_slot` on a memory array (`mem`) keep movement clean as depth grows.
- **Don't let incomplete FIFO mastery block Week 5:** Week 5 moves into Vivado, constraints (XDC), synthesis/implementation reports, clock enables, and debouncing—you can keep revisiting pointer/FIFO mechanics incrementally without stalling your schedule.

---

## Questions & Answers

### 1. Is having 2 flip-flops in a row common, and why use 2 instead of 1?
**Yes, very common.** A single flip-flop sampling an external/asynchronous signal can go metastable right on a clock edge and pass a glitchy/undecided value straight downstream. With two flip-flops in series, the first stage absorbs the uncertain edge and gets a clock cycle to settle before the second stage captures it—at the cost of a 2-clock latency.

### 2. Are `assign empty` and `assign full` at the bottom of the module in the right place, and how do they work?
**Yes.** Because continuous `assign` statements describe hardware connections rather than top-to-bottom software lines, placing them at the bottom works cleanly.
- `empty = (count == 2'd0)` sets `empty` to `1` when `count` is `0` (and `0` otherwise).
- `full = (count == 2'd2)` sets `full` to `1` when `count` reaches max capacity (`2` in a 2-slot queue, and `0` otherwise).
- When `count` is in between (like `1`), neither `empty` nor `full` is `1` because `count` already tracks how many items are stored.

### 3. Why use `do_push` and `do_pop` helper signals?
`do_push = push && !full` and `do_pop = pop && !empty` express whether a push or pop is *actually allowed* on the current cycle (preventing overflow when full or underflow when empty). Naming them once avoids repeating `!full` and `!empty` across multiple branches.

### 4. In the pointer-based `tiny_queue`, do we stop using `slot0` and `slot1`?
**Yes.** Instead of physically shifting items from `slot0` to `slot1`, you store items in `mem[0]` and `mem[1]` and advance `write_slot` (where the next item is written) and `read_slot` (where the next item is read from).

