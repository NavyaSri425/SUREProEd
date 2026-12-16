## Objective

Design and verify a **32-bit × 256-location True Dual-Port RAM** using the RAM implementation provided in the repository **verilog-basics**. The assignment focuses on RAM architecture, clocked memory operation, read latency, testbench development, self-checking verification, and file operations.

* **Repository:** https://github.com/s-bear/verilog-basics

> **Important:** Do not generate RAM/BRAM IP using Vivado, Quartus, or another vendor IP catalog. Use the RAM implementation supplied in the repository.

---

### 3.1 Study and Simulate the RAM

Use the True Dual-Port RAM implementation from the repository.

| Parameter | Requirement |
| :--- | :--- |
| Data width | 32 bits |
| Memory depth | 256 locations |
| Address width | 8 bits |

* Port A for writing
* Port B for reading

Create a simple testbench demonstrating:
* Writing data to one address using Port A.
* Reading that address using Port B.
* Writing different data to another address and reading it back.
* Accessing different addresses through the two ports.

**Required observation:** Determine from simulation how many clock cycles after applying a read address the corresponding data becomes available. Demonstrate this using a waveform and explain your observation.

## 3.2 Automatic Memory Test

Develop a self-checking testbench for the RAM.

### Step 1: Write

Generate incremental data and write it to all 256 locations using Port A:

```text
Address 0   → 00000000
Address 1   → 00000001
Address 2   → 00000002
...
Address 255 → 000000FF
```

**All addresses must be written before the readback phase begins.**

### Step 2: Read

Use Port B to read the contents sequentially: `0 → 1 → 2 → ... → 255`.

### Step 3: Check

For every address, calculate the expected value and compare it with the RAM output. Maintain an error counter and report address, expected data, and received data for mismatches.

```text
--------------------------------------
MEMORY TEST COMPLETE
Addresses tested : 256
Errors           : 0
RESULT           : PASS
--------------------------------------
```
