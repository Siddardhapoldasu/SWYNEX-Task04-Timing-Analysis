# SWYNEX Task 04 – Timing Analysis and Simulation Results

Verilog RTL and simulation-report project for **SWYNEX VLSI Design Internship – Task 04: Document Timing and Results**.

## Objective

Document the digital controller's simulated input/output waveforms, observation intervals, timing assumptions, and validation results. This is a functional RTL simulation exercise; it does not claim physical timing signoff.

## Design

The combinational controller has four 1-bit inputs and one 1-bit output.

| Signal | Direction | Description |
|---|---|---|
| `reset` | Input | Active-high reset |
| `enable` | Input | Output enable |
| `input_a` | Input | Data input A |
| `input_b` | Input | Data input B |
| `output_y` | Output | Controller output |

Boolean expression:

```verilog
assign output_y = (~reset) & enable & input_a & input_b;
```

The output is HIGH only when reset is LOW and enable, input_a, and input_b are HIGH.

## Repository files

- `digital_controller.v` – combinational RTL design under test.
- `tb_timing_analysis.v` – timed testbench for 16 supplied cases and two labelled synthetic checks.
- `practice-data.csv` – supplied 16-row practice dataset copied without changing its values.
- `validation-template.csv` – validation summary template.
- `simulation_report.md` – timing assumptions, workflow, and report structure.
- `.gitignore` – excludes temporary Vivado/simulator outputs.

## Timing methodology

The DUT contains no clock and no explicit delay statements. The testbench applies each input vector at a 10 ns interval and samples the output 1 ns after the input assignment. The 1 ns interval is a simulation observation/settling allowance, not a measured gate delay or a physical propagation-delay specification.

The testbench covers:
- T01–T16: the supplied practice-data vectors.
- T17: synthetic unknown input (`X`) to represent a missing/unknown logic value.
- T18: synthetic reset-priority case with reset HIGH and all other inputs HIGH; expected output is LOW.

## Run in Xilinx Vivado

1. Create or open an RTL project.
2. Add `digital_controller.v` under **Design Sources**.
3. Add `tb_timing_analysis.v` under **Simulation Sources**.
4. Set `tb_timing_analysis` as the simulation top.
5. Run **Simulation → Run Behavioral Simulation**.
6. Review the Tcl Console for the per-case results and summary.
7. Add `reset`, `enable`, `input_a`, `input_b`, and `output_y` to the waveform window.
8. Run to completion and inspect the waveform over the full simulation interval.
9. The testbench attempts to write `timing_results_simulated.csv` in the simulator's current working directory.

## Current status

The project files define the test procedure. Run the testbench in Vivado and replace any pending observed results with the actual console output. Do not report a test as passed until the observed result and evidence have been checked.

## Limitations

- Functional RTL simulation only.
- No clocked timing analysis, static timing analysis, routed delays, board measurements, or physical signoff are included.
- The supplied CSV values are fictional practice data.
- T17 and T18 are clearly labelled synthetic checks; they are not additional supplied CSV records.
- The `X` state is a Verilog simulation value, not a physical voltage.

## Tools

Verilog HDL · Xilinx Vivado behavioral simulator
