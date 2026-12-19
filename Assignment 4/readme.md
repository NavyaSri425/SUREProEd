# Asynchronous FIFO with Dual-Clock FSM Controllers

A synthesizable Verilog/SystemVerilog implementation and verification suite for an **8-bit × 64-deep Asynchronous FIFO** driven by two independent Finite State Machines (FSMs) operating across asynchronous clock domains (`clkA` and `clkB`).

The underlying Gray-code pointer FIFO architecture is adapted from [s-bear/verilog-basics (`fifo_async.v`)](https://github.com/s-bear/verilog-basics/blob/master/fifo_async.v) and paired with a synchronous dual-port RAM, multi-stage clock-domain crossing (CDC) synchronizers, and autonomous read/write controllers.

---

## 📋 Table of Contents
- [Design Specifications](#design-specifications)
- [Architecture & CDC Overview](#architecture--cdc-overview)
- [FSM State Diagrams](#fsm-state-diagrams)
- [Clock Configuration Scenarios](#clock-configuration-scenarios)
- [Verification Requirements](#verification-requirements)
- [FIFO Behavior Observations](#fifo-behavior-observations)
- [Running the Simulation](#running-the-simulation)

---

## ⚙️ Design Specifications

| Parameter | Specification |
| :--- | :--- |
| **FIFO Type** | Asynchronous (Dual-Clock, Gray-Code Pointers) |
| **FIFO Depth** | 64 entries (`AddrWidth = 6`) |
| **Data Width** | 8 bits (`DataWidth = 8`) |
| **Write Clock** | `clkA` |
| **Read Clock** | `clkB` |
| **Reset** | Active-high (`write_reset` in `clkA`, `read_reset` in `clkB`) |
| **CDC Synchronizer** | 2-stage flip-flop synchronizer (`SyncStages = 2`) |
| **Read Semantics** | First-Word Fall-Through (FWFT) — `read_data` is valid whenever `fifo_empty == 1'b0` |
| **Data Sequence** | Repeating 4-byte pattern: `0x00 → 0x01 → 0x02 → 0x03 → 0x00 ...` |

---

## 🏗️ Architecture & CDC Overview

The top-level system isolates the write and read logic into completely independent clock domains with no shared combinational paths:

1. **Write Domain (`clkA`)**:
   - **Write Controller FSM**: Generates the 4-value incremental payload (`0x00` to `0x03`), asserts `write_en` whenever `fifo_full` is deasserted, and increments the payload only on a valid write handshake (`write_en && !fifo_full`).
   - **Write Pointer & Full Logic**: Maintains a 7-bit binary and Gray-coded write address (extra MSB tracks pointer wrap-around) and compares it against the synchronized read Gray pointer to generate `fifo_full`.
2. **Read Domain (`clkB`)**:
   - **Read Controller FSM**: Monitors `fifo_empty`, captures `read_data` on every active read cycle (`!fifo_empty`), asserts `read_en` to advance the read pointer, and self-checks incoming bytes against the expected `0x00 → 0x01 → 0x02 → 0x03` sequence.
   - **Read Pointer & Empty Logic**: Maintains a 7-bit binary and Gray-coded read address and compares it against the synchronized write Gray pointer to generate `fifo_empty`.
3. **Dual-Port Memory (`ram_dp`)**:
   - True dual-clock memory supporting simultaneous writes on `posedge clkA` and reads on `posedge clkB`.

---

## 🔄 FSM State Diagrams

### 1. Write Controller FSM (`clkA` Domain)

```mermaid
stateDiagram-v2
    [*] --> IDLE : write_reset = 1
    IDLE --> WRITE : write_reset = 0
    WRITE --> WRITE : fifo_full == 1\n(Hold write_data, write_en = 0)
    WRITE --> WRITE : fifo_full == 0\n(write_en = 1, write_data = (write_data + 1) mod 4)
    WRITE --> IDLE : write_reset = 1
```

* **State `IDLE`**: Resets `write_data` to `0x00` and keeps `write_en = 0` while `write_reset` is active.
* **State `WRITE`**: Drives `write_en = ~fifo_full`. On every rising edge of `clkA` where `fifo_full == 0`, the current byte is committed to the FIFO and `write_data` advances modulo 4 (`0x00 → 0x01 → 0x02 → 0x03 → 0x00`). When `fifo_full == 1`, `write_en` deasserts and `write_data` holds steady so no data is dropped or overwritten.

---

### 2. Read Controller FSM (`clkB` Domain)

```mermaid
stateDiagram-v2
    [*] --> IDLE : read_reset = 1
    IDLE --> READ : read_reset = 0
    READ --> READ : fifo_empty == 1\n(Wait, read_en = 0)
    READ --> READ : fifo_empty == 0\n(Capture & verify read_data, read_en = 1,\nexpected_data = (expected_data + 1) mod 4)
    READ --> IDLE : read_reset = 1
```

* **State `IDLE`**: Initializes `expected_data` to `0x00`, clears error flags, and holds `read_en = 0` while `read_reset` is active.
* **State `READ`**: Continuously checks `fifo_empty`. Because the FIFO operates in First-Word Fall-Through (FWFT) mode, valid data is already present on `read_data` as soon as `fifo_empty == 0`. On each rising edge of `clkB` with `fifo_empty == 0`, the FSM captures `read_data`, compares it against `expected_data`, asserts `read_en = 1` to pop the entry, and updates `expected_data` modulo 4.

---

## ⏱️ Clock Configuration Scenarios

The testbench automatically runs all three clock frequency combinations sequentially within a single simulation:

| Scenario | Write Clock (`clkA`) | Read Clock (`clkB`) | Clock Ratio (`clkA : clkB`) | Primary Stress Condition |
| :--- | :--- | :--- | :--- | :--- |
| **Case 1** | `100 MHz` (`10.00 ns`) | `100 MHz` (`10.00 ns`) | `1 : 1` (Matched rate, arbitrary phase) | Steady-state throughput & CDC latency |
| **Case 2** | `100 MHz` (`10.00 ns`) | `75 MHz` (`13.33 ns`) | `4 : 3` (Fast write / slow read) | Backpressure & `fifo_full` assertion |
| **Case 3** | `75 MHz` (`13.33 ns`) | `100 MHz` (`10.00 ns`) | `3 : 4` (Slow write / fast read) | Underflow protection & `fifo_empty` assertion |

---

## ✅ Verification Requirements

For each clock scenario, the self-checking testbench verifies:
- [x] **Protocol Compliance**: `write_en` never asserts when `fifo_full == 1`; `read_en` never asserts when `fifo_empty == 1`.
- [x] **Data Integrity & Ordering**: Every popped byte strictly follows `0x00 → 0x01 → 0x02 → 0x03 → 0x00` with zero skipped, duplicated, or corrupted values.
- [x] **Reset Recovery**: Asserting `write_reset` and `read_reset` cleanly restores pointers, flags (`fifo_empty = 1`, `fifo_full = 0`), and FSM states between test cases.
- [x] **Waveform Visibility**: Dumps `write_en`, `read_en`, `write_data`, `read_data`, `fifo_full`, `fifo_empty`, and error counters for visual inspection.

---

## 📊 FIFO Behavior Observations

| Clock Scenario | `fifo_full` Behavior | `fifo_empty` Behavior | Throughput & Latency Notes |
| :--- | :--- | :--- | :--- |
| **Case 1 (`100 MHz / 100 MHz`)** | Remains `0` throughout normal operation because read rate matches write rate. | Asserts initially after reset; deasserts once the first write propagates through the 2-stage `clkB` synchronizer, then stays `0` during continuous streaming. | Achieves steady 1 word per `10 ns` transfer rate after initial CDC synchronization latency (~2–3 `clkB` cycles). |
| **Case 2 (`100 MHz / 75 MHz`)** | Gradually fills the 64-entry buffer (`+1` net entry every `40 ns`) until `fifo_full` asserts. Once full, `fifo_full` toggles periodically as `clkB` frees single slots and `clkA` immediately refills them. | Deasserts shortly after the first write and remains `0` continuously since writes outpace reads. | Demonstrates pessimistic `fifo_full` deassertion: `clkA` waits for the synchronized Gray read pointer before resuming writes, preventing overflow. |
| **Case 3 (`75 MHz / 100 MHz`)** | Never asserts (`0` throughout) because the read domain drains entries faster than `clkA` produces them. | Toggles frequently between `0` and `1` whenever `clkB` drains the newly written word and waits for the next synchronized write pointer update. | Effective throughput is bounded by the slower `75 MHz` write clock; pessimistic `fifo_empty` prevents premature reads on stale pointers. |


---

## 🚀 Running the Simulation

### Using Xilinx Vivado
1. Create a new RTL project and add all `.v` files as **Design Sources** and `tb_async_fifo.sv` as a **Simulation Source**.
2. Set `tb_async_fifo` as the simulation top module and click **Run Behavioral Simulation**.
3. Add `write_en`, `read_en`, `write_data`, `read_data`, `fifo_full`, and `fifo_empty` to the waveform viewer to inspect all three clock scenarios.
