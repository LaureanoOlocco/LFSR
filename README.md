# LFSR

Development of an LFSR module and its checker for a MAC module.

The design consists of an 8-bit Galois LFSR pseudo-random sequence generator and an LFSR checker that verifies, on every valid cycle, that the received value matches the expected next value of the sequence. Both modules are written in Verilog, verified with testbenches, and implemented on a Digilent Nexys 4 (Artix-7) board.

## Repository layout

| Path | Contents |
|---|---|
| `rtl/LFSR_generator.v` | 8-bit Galois LFSR generator with configurable seed |
| `rtl/LFSR_Checker.v` | Checker that locks onto the generator sequence and flags mismatches |
| `rtl/top.v` | Top-level module connecting generator, checker and board I/O |
| `tb/tb_LFSR_generator.v` | Testbench for the generator and checker (reset tasks, seed task, periodicity tests) |
| `tb/tb_top.v` | Testbench for the top-level module, including sequence corruption |
| `boards/Nexys-4-Master.xdc` | Pin constraints for the Nexys 4 board |
| `tb_LFSR_generator_behav.wcfg` | Vivado waveform configuration |
| `TopLevel.excalidraw` | Top-level block diagram |
| `img/` | Simulation waveforms and on-board test capture |
| `LFSR.pdf` | Original assignment statement (Spanish) |
| `LFSRTestbench.exe` | Tool supplied with the assignment to evaluate tap combinations |

## Modules

### `LFSR_generator`

| Port | Direction | Description |
|---|---|---|
| `clk` | in | Clock |
| `i_valid` | in | A new value is generated only while asserted |
| `i_rst` | in | Asynchronous reset; loads the fixed seed `8'hFF` |
| `i_soft_reset` | in | Synchronous reset; registers the value present on `i_seed` |
| `i_seed[7:0]` | in | Seed loaded on `i_soft_reset` |
| `o_LFSR[7:0]` | out | Current LFSR value |

The register uses a Galois configuration: the feedback bit is shifted into bit 0 and XORed into bits 1, 5 and 6. The feedback term includes a zero-detect on bits `[6:0]`, which inserts the all-zero state into the sequence; the resulting period is 256 states (every 8-bit value).

### `LFSR_Checker`

| Port | Direction | Description |
|---|---|---|
| `clk` | in | Clock |
| `i_valid` | in | Valid signal from the generator |
| `i_LFSR[7:0]` | in | Value received from the generator |
| `i_rst` | in | Asynchronous reset; clears counters and unlocks |
| `o_lock` | out | High while the checker is locked onto the sequence |

The checker runs its own copy of the LFSR and compares it with the received value on every valid cycle. While unlocked, a mismatch causes it to reload its internal LFSR from `i_LFSR`. Lock and unlock thresholds follow the assignment: the checker locks after at least 5 consecutive valid values and unlocks after at least 3 consecutive invalid values.

### `top`

Instantiates both modules. The seed is formed from four switches (`{4'b0000, i_sw}`), and `i_corrupt` inverts bit 0 of the value sent to the checker, which forces it to unlock.

## Board mapping (Nexys 4)

| Signal | Pin | Board resource |
|---|---|---|
| `clk` | E3 | 100 MHz oscillator |
| `i_sw[3:0]` | U9, U8, R7, R6 | SW0–SW3 (seed, low nibble) |
| `i_valid` | R5 | SW4 |
| `i_corrupt` | P4 | SW15 |
| `i_btn` (soft reset) | E16 | BTNC |
| `i_rst` | F15 | BTNU |
| `o_led` (lock) | T8 | LD0 |

## Simulation

With Vivado, add `rtl/` and `tb/` as sources and open `tb_LFSR_generator_behav.wcfg` for the waveform layout.

With Icarus Verilog:

```sh
# Generator + checker
iverilog -g2012 -o tb_gen rtl/LFSR_generator.v rtl/LFSR_Checker.v tb/tb_LFSR_generator.v
vvp tb_gen

# Top level
iverilog -g2012 -o tb_top rtl/LFSR_generator.v rtl/LFSR_Checker.v rtl/top.v tb/tb_top.v
vvp tb_top
```

## Assignment summary

The full statement is in `LFSR.pdf` (Spanish). Its requirements are:

1. **Generator.** Use `LFSRTestbench.exe` to find the tap combination with the longest sequence before repetition, then implement it in Verilog with a configurable initial seed, a new value generated only when `i_valid` is asserted, an asynchronous reset `i_rst` that loads the fixed seed, and a synchronous reset `i_soft_reset` that registers `i_seed`.
2. **Generator verification.** Build a testbench with a 10 MHz clock, a reset held for no less than 1 µs and no more than 250 µs, a `valid` signal that changes randomly every clock cycle, a task that changes `i_seed`, and two tasks that hold the asynchronous and synchronous resets for a random time.
3. **Periodicity tests.** Test the generator period with a fixed seed and with random seeds.
4. **Checker.** Create a module connected to the generator output that checks every cycle that the received value is correct, exposing `o_lock`; it locks after at least 5 new valid values and unlocks after at least 3 new invalid values.
5. **Checker verification.** Connect the checker in the testbench, add a process that reports every change of `o_lock` and its new value, and test: valid traffic for at least one full period without unlocking; 4 valid values and 1 invalid (never locks); 2 invalid and 1 valid once locked (never unlocks); 5 valid and 3 invalid cycles (always alternates between lock and unlock); and resets at random times (always relocks).

## Results

Generator and checker waveforms:

![Generator and checker waveform](img/Screenshot%202024-09-04%20221134.png)

![Checker locking onto the sequence](img/Screenshot%202024-09-05%20140200.png)

On-board test with `i_corrupt`:

![Nexys 4 board test](img/i_corrupt.jpg)
