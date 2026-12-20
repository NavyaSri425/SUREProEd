# Happy Birthday Digital System

A complete synchronous digital system implemented in Verilog HDL that generates a continuous 10-bit serial bit stream at 10 kHz, detects a target 9-bit Date of Birth (`Month + Date`) pattern with overlapping match support, and displays the number of detections per second on a multi-digit seven-segment display.

---
---

## Overview
- **System Clock:** 10 kHz shared synchronous clock (`i_clk`)
- **Transmitter:** 10-bit up-counter (`0`–`1023`) serialized LSB-first at 10 kbps (1 kHz frame rate)
- **Receiver / Detector:** Real-time 9-bit overlapping sequence detector (Shift-Register Comparator or Mealy/Moore FSM)
- **Measurement Window:** Exact 1-second hardware timer (`10,000` clock cycles) that latches the detection count, pulses `o_hit_count_valid`, and resets the hit counter
- **Display Output:** Binary-to-BCD converter driving `NumDig` seven-segment display digits (`[NumDig*7-1:0]`)

---

## Encoding Format
The target birthday pattern is encoded as a **9-bit binary word** formed by concatenating the 4-bit Month (`1`–`12`) and 5-bit Date (`1`–`31`):

| Field | Bit Width | Range | Description | Example (July 10) |
| :--- | :---: | :---: | :--- | :---: |
| **Month** | 4 bits | `1` – `12` | Binary representation of birth month | `4'b0111` (7) |
| **Date** | 5 bits | `1` – `31` | Binary representation of birth day | `5'b01010` (10) |
| **Target Pattern** | **9 bits** | — | Combined `{Month[3:0], Date[4:0]}` | `9'b0111_01010` |

> **Note on Bit Ordering:** Because the transmitter shifts out bits **LSB-first** (`data[0]` to `data[9]`), the receiver must account for bit arrival order when matching the 9-bit pattern.

---

## System Architecture

```text
                  +--------------------------------------------------+

                  |               TOP LEVEL MODULE                   |
                  |                                                  |
  i_clk --------->+---> [ Transmitter (tx_gen) ]                     |
  i_rst --------->+          |                                       |
  i_tx_ena_n ---->+          +--> o_tx_bit (Serial Stream)           |

                  |                   |                              |
                  |                   v                              |
                  |     [ 9-Bit Overlapping Detector ]               |
                  |                   |                              |
                  |                   +--> match_pulse               |
                  |                            |                     |
                  |                            v                     |
                  |     [ 1-Sec Timer & Hit Counter / Latch ] ------>+---> o_hit_count_valid

                  |                            |                     |
                  |                            v                     |
                  |     [ Binary-to-BCD & 7-Segment Driver ] ------->+---> o_hit_count [NumDig*7-1:0]
                  +--------------------------------------------------+

---

## Sub-Module Breakdown

1. **Transmitter (`tx_gen`)**
   - Maintains a 10-bit data counter (`0`–`1023`) and a 4-bit bit-index counter (`0`–`9`).
   - Outputs `data[bit_count]` on `o_tx_bit` each clock cycle while `i_tx_ena_n == 0`.
   - Asserts `o_tx_done` and increments `data` every 10 clock cycles.

2. **9-Bit Sequence Detector**
   - Samples `o_tx_bit` on every rising edge of `i_clk`.
   - Supports **overlapping detections** (bits from the tail of one match can form the prefix of the next match).
   - Can be implemented either via a **9-bit shift register + equality comparator** or a **9-state overlapping FSM**.

3. **1-Second Timer & Hit Counter**
   - Counts matches during a `10,000`-cycle (`1 s`) window.
   - At cycle `9,999`, latches the accumulated hit count into the display register, asserts `o_hit_count_valid` for 1 clock cycle, and resets the running hit counter for the next second.

4. **BCD & Seven-Segment Decoder**
   - Converts the latched binary hit count into `NumDig` Binary-Coded Decimal (BCD) digits (e.g., Tens and Ones).
   - Maps each BCD digit (`0`–`9`) to its corresponding 7-bit segment pattern `{a, b, c, d, e, f, g}`.

---
```

### Simulation Steps (Icarus Verilog / Vivado)
1. **Generate 10 kHz Clock:** Toggle `i_clk` every `#50000` ns (`50 µs` half-period = `100 µs` period).
2. **Apply Reset:** Assert `i_rst = 1` for at least 2 clock cycles, then deassert (`i_rst = 0`) and drive `i_tx_ena_n = 0`.
3. **Run Multi-Second Simulation:** Simulate for at least `2.5` seconds (`25,000` clock cycles) to observe at least two 1-second display updates (`o_hit_count_valid` pulses) and verify the latched `o_hit_count` value.
