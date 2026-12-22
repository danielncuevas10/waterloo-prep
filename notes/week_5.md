# Week 5 Recap & Key Q&A

## What Was Built & Practiced
- **Clock-enable generator (`tick_gen`):** Built a parameterized counter using `$clog2` (with a width guard) that emits a 1-cycle `tick` pulse on the 100 MHz clock instead of creating a slow derived clock.
- **Button debouncer (`debounce`):** Built a 3-stage filter combining a 2-flop synchronizer (`sync_ff1` / `sync_ff2`), a stability/hold counter (`steady_cycles` + `stable_q`), and a rising-edge detector (`pulse`).
- **Self-checking testbenches (`tb_tick_gen`, `tb_debounce`):** Verified single-cycle pulses, exact period spacing, glitch rejection, and `!==` checks in Icarus Verilog (`iverilog` / `vvp`).
- **Deferred board bring-up plan:** Scoped `seven_seg`, mod-6 counters, a 1 Hz LED blinker, Vivado utilization/timing reports, and the Basys 3 comparison write-up as a clean carryover after travel.

---

## Key Takeaways & Important Things
- **Clock enables beat derived clocks:** Keeping all flip-flops on `posedge clk` and gating updates with `tick` avoids clock-skew, routing, and static timing blind spots.
- **Bounce filtering separates noise from intent:** Resetting `steady_cycles` whenever `sync_ff2 == stable_q` keeps short bounces from falsely committing a new button state.
- **Testbench timing avoids races:** Driving stimulus around `negedge clk` and sampling after `#1` post-edge keeps assertions clean and repeatable.
- **Carryover is normal:** Finishing simulation first and saving Basys 3 bring-up + reports for when you're back at the board keeps momentum without rushing.

---

## Questions & Answers

### 1. Why use a `tick_gen` enable pulse instead of `always_ff @(posedge slow_clk)`?
Derived clocks from logic can introduce skew, bypass clean clock-tree constraints, and create extra clock domains. A 1-cycle `tick` keeps everything on the primary 100 MHz clock while still pacing slow actions like blinking or display multiplexing.

### 2. Why does `debounce` still need `sync_ff1` and `sync_ff2` before the counter?
External button presses are asynchronous to `clk`. The two-flop chain absorbs metastability before any comparison or counter logic reads the signal.

### 3. What is `steady_cycles` actually doing, and why use `pulse` in addition to `clean_out`?
`steady_cycles` tracks how many consecutive cycles `sync_ff2` disagrees with `stable_q` before committing a change. `clean_out` holds the settled level, while `pulse = stable_q & ~clean_prev` gives a 1-cycle rising-edge trigger so a counter advances once per press instead of repeating while held.

### 4. Is a testbench required for every RTL module, and why did the output name not have to be `build/tb_debouncer`?
Unit testbenches are standard practice for verifying contracts early, though they get much shorter once you reuse habits and helpers. Output binary names (`sim_debounce` vs. `build/tb_debounce`) are just naming/folder choices—keeping generated artifacts in an ignored build directory is mainly for cleanliness.

### 5. What should I finish first when I return to the Basys 3?
Add `seven_seg` and your mod-6 counters, wire `top_week5.sv` (with the 1 Hz LED blinker and debounced vs. undebounced comparison), run Vivado synthesis/implementation for LUT/FF/IO/WNS numbers, and log the 30-second blink and 10-press checks.