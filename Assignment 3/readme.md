# Sequence Birthday Detector Circuit (`101101101`)

Designed Mealy FSM sequence detector for the pattern `1011_01101` (i.e., `NOVEMBER 13`)

## Design Details
- **Target Sequence:** `1011_01101` (9 bits)
- **FSM Type:** Mealy (output `y` depends on current state and input `x`)
- **Mode:** by using overlapping and non-overlapping
- **States:** `s0`–`s8` (4-bit encoding)

### Ports
| Port | Direction | Description |
| :--- | :--- | :--- |
| `clk` | input | Clock signal |
| `rst` | input | Synchronous active-high reset |
| `i_seq` | input | Serial input bit stream |
| `detected` | output | Pulses high (`1`) when `1011_01101` is detected |


## Verification

Verified the circuit using both overlapping and non-overlapping condition with same testbench by modifying the state transition in sequence detector module.

* Refer the attached waveforms.
