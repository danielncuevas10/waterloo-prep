Use <= in clocked flip-flop blocks (always_ff), and = in combinational blocks (always_comb)

## Why

<= (non-blocking) means: "Everyone read the old values at the same time, then update together at the clock tick."

= (blocking) means: "Do line 1 right now, change the variable immediately, then let line 2 read the brand-new value."

## Example

Imagine four runners in a relay race (r0, r1, r2, r3) waiting for a starting whistle (posedge clk):

**With <=**: Every runner looks at the runner behind them before the whistle blows, and on the whistle they all step forward one spot at once (0001 -> 0010 -> 0100 -> 1000).

**With =**: Runner 0 grabs the 1 at the whistle and immediately hands it to Runner 1, who hands it to Runner 2, who hands it to Runner 3—all on the same whistle (1111), then 0000 on the next.

# Timing

1- **Setup violation**: Data changes yoo close the rising edge before the flip-flop finishes sampling it. So the output can end up wrong or go **metastable**, which is undecided between 0 and 1 for an unpredictable time.

2- **Hold violation**: Data changes too soon after the rising edge while the flip-flop is still closinb its latch. It can corrupt the value that was supposed to be captured and because it happens right after the clock edge, it can corrupt the data that just arrived.

**Slowing the clock:**

- **Fixes setup violations**: A slower clock means a longer clock period (more time between rising edges), giving slow combinational logic more time to settle before the next posedge clk.

- **Does NOT fix hold violations**: Hold time is a race right around the same clock edge (data changing too soon after posedge clk). Making the time until the next clock edge longer doesn’t slow down how fast a signal changes right after the current edge.

**Slack**:
logic_delay + t_setup > clock_period:

Think of slack as your timing margin: 
Slack = Required_Time - Arrival_Time (or Clock_Period - (Logic_Delay + t_setup)).

If logic_delay + t_setup is bigger than the clock period, the signal arrives late by that extra amount, so the slack is negative (a timing violation; the design can fail at that clock speed). Positive slack means you have breathing room to spare.

**What is CDC (Clock Domain Crossing)?**
Inside a chip, different blocks can run on different clocks—for example, a fast 100 MHz core clock and a slower 25 MHz peripheral clock, or two clocks that aren't locked to each other. Each clock defines a clock domain (a region of flip-flops driven by that clock).

**CDC happens** whenever a signal generated in one clock domain is sampled by a flip-flop in a different clock domain. Because the sender clock and receiver clock don't share a fixed timing relationship, the signal can change right while the receiver's clock edge is ticking—causing a setup/hold violation and possible metastability (a flip-flop hovering undecided between 0 and 1 before settling).

1. **Why two flip-flops (a 2-FF synchronizer) and not one?**
If you use only one flip-flop in the receiving clock domain and it goes metastable, its output can be unstable right away—feeding a glitchy/undecided value into the rest of your circuit on that very same cycle. Adding a second flip-flop gives the first flip-flop roughly one full clock period to finish settling before the second flip-flop samples it. 

2. **Why does a third flip-flop help only marginally?**
Once metastability starts, the chance that a flip-flop is still unresolved drops exponentially as you wait longer. Going from 1 flop to 2 flops gives you a huge safety boost (adding a full cycle of settling time). Adding a 3rd flop shrinks the remaining tiny failure odds even further, but the biggest leap already happened—and every extra flop adds another clock cycle of latency.


3. **Why can't a single-bit synchronizer (or one per wire) safely cross a multi-bit bus?**
If you put separate 2-FF synchronizers on each wire of an 8-bit bus, different bits can cross or settle on different clock edges. The receiver might capture some bits from the old number and some from the new number—producing a fake/torn value that never existed. That's why multi-bit data uses a FIFO or handshake instead.