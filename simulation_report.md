# Simulation Report – SWYNEX Task 04

## 1. Purpose

Document the simulated waveform behaviour and timing assumptions for the fictional digital-controller practice case. The work is based on the supplied `practice-data.csv` and its data dictionary.

## 2. Design summary

The controller is combinational:

```verilog
output_y = (~reset) & enable & input_a & input_b;
```

Inputs: `reset`, `enable`, `input_a`, `input_b`. Output: `output_y`.

## 3. Input data

The supplied practice dataset contains 16 records and six fields: `case_id`, `reset`, `enable`, `input_a`, `input_b`, and `expected_output`. Values are fictional practice values. The original field names and binary values are retained in `practice-data.csv`.

## 4. Timing assumptions

- The DUT is combinational and has no clock.
- The RTL contains no explicit propagation-delay model.
- Each test vector is applied at a 10 ns interval.
- The output is sampled 1 ns after input assignment to allow the simulator's zero-time/delta-cycle updates to settle.
- The 1 ns sampling offset is a testbench observation interval only. It is not a measured propagation delay.
- No setup/hold time, clock frequency, routed interconnect delay, or physical timing margin is inferred.

## 5. Validation plan

| Test | Scenario | Expected output | Data origin |
|---|---|---:|---|
| T01 | Normal input: reset=0, enable=0, input_a=0, input_b=0 | 0 | Supplied practice data |
| T02 | Missing/unknown input: input_b=X with other enabling terms asserted | X | Synthetic |
| T03 | Reset asserted while enable, input_a and input_b are HIGH | 0 | Synthetic reset-priority case |

The testbench also runs all 16 supplied practice-data vectors (T01–T16), then the two synthetic checks (T17–T18).

## 6. Results

**Status: Pending execution in the user's Vivado environment.**

After running `tb_timing_analysis`, record the actual PASS/FAIL counts from the Tcl Console and inspect the waveform. Do not fill in observed values or claim success until the simulation has been run and the evidence reviewed.

The testbench is configured to generate `timing_results_simulated.csv` in the simulator's current working directory. Confirm the file exists and inspect its contents after simulation.

## 7. Waveform evidence to capture

Capture a readable Vivado waveform showing:
- `reset`, `enable`, `input_a`, and `input_b` transitions.
- `output_y` response.
- The simulation time scale and time cursor around representative transitions, including the active case (T08) and reset-priority case (T18).

Also capture the Tcl Console showing per-case results and the final PASS/FAIL summary. Add the genuine screenshots to the repository after the simulation run.

## 8. Reproduction workflow

1. Open the project in Xilinx Vivado.
2. Add `digital_controller.v` as a design source.
3. Add `tb_timing_analysis.v` as a simulation source and set it as top.
4. Run behavioral simulation.
5. Review the Tcl Console and waveform.
6. Check the generated CSV output if available.
7. Update this report and `validation-template.csv` using the observed results.
8. Save the console and waveform screenshots as evidence.

## 9. Limitations

This is functional RTL simulation only. It is not synthesis timing analysis, static timing analysis, post-route timing analysis, FPGA board measurement, or physical signoff. T17 and T18 are synthetic test scenarios and must not be represented as supplied CSV records.
