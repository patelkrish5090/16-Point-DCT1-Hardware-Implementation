# RTL Rumble: Implementation of 16-point DCT

**Krish Patel (2023A3PS0226G)**  
**Keshav Joshi (2023AAPS0592G)**  
**TEAM OVERCOOK3D**

---

## Problem Statement

Discrete Cosine Transform (DCT) is a popular compression algorithm used in image and video compression. The complexity and scalability of this algorithm has led to various works in the field to develop an efficient and optimized hardware implementation of the algorithm.

The central aim of this problem is to create an optimized hardware implementation of a **16-point fast DCT-II algorithm on an FPGA board**.

---

## Devised Solution

For this implementation, we make use of a **4-stage pipelined butterfly network** of a 16-point Discrete Cosine Transform (DCT).

- The system sequentially loads 16 input samples (8 pairs: `INPUT_A` and `INPUT_B`) into an internal buffer in mirrored order:
  - (1 & 15), (2 & 14), and so on.
- Inputs are left-shifted to support **8-bit fractional precision**.
- Each stage performs:
  - Subtraction
  - Constant-coefficient multiplication
  - Scaled recombination
- Multiplication results are truncated to maintain **8-bit precision**.
- The algorithm scales progressively from 2 inputs to 16 inputs.

---

## Methodology

The computation is broken down into multiple stages:

- **block1**
- **block2**
- **block3**

Each stage:

1. Bifurcates inputs into top and bottom signals
2. Performs subtraction
3. Multiplies bottom inputs with fixed-point cosine coefficients
4. Truncates multiplication result `[39:8]` to maintain 8-bit fractional precision
5. Recombines results using sum/difference logic

This hierarchical butterfly decomposition ultimately produces the 16 DCT outputs.

---

## Implementation

The design was implemented on:

- **Zedboard XC7020CLG484-1 FPGA**
- **Xilinx Vivado ML Edition 2025.2**

---

# Modules

The design consists of 5 key modules:

- `DCT` (Top Module)
- `Pipeline`
- `block1`
- `block2`
- `block3`

---

## DCT Top-Level Module

- Acts as controller and I/O interface.
- Inputs loaded serially when `start` is asserted.
- 8 clock cycles fill `input_data[0:15]` in mirrored order.
- Transitions:
  - `LOAD` → `COMPUTE` → `OUTPUT`

### Compute Phase
- Asserts `valid_in` for one cycle.
- Waits for `valid_out` from pipeline.

### Output Phase
- 32-bit signed outputs truncated to maintain 8-bit fractional precision.
- Outputs transmitted in pairs:
  - `OUTPUT_A`, `OUTPUT_B`
  - `INDEX_A`, `INDEX_B`
- `output_en` indicates valid output.

---

## Pipeline Module

Implements a **4-stage pipelined 16-point fixed-point DCT core**.

- Inputs: sixteen 8-bit values
- Outputs: sixteen 32-bit signed values
- Latency: 4 clock cycles

### Stage 1
- Symmetric add/sub:
  - `extend_in[0] ± extend_in[15]`
- Produces even and odd components.

### Stage 2
- Even branch → 4-point DCT
- Odd branch → `block3` using `C_PI4`

### Stage 3
- Further decomposition
- Uses `block2` with:
  - `C_PI4`
  - `C_PI8`
  - `C_3PI8`

### Stage 4
Final cosine coefficient multiplications:

- `C_PI4`
- `C_PI8`
- `C_3PI8`
- `C_PI16`
- `C_3PI16`
- `C_5PI16`
- `C_7PI16`

`valid_sr` shift register ensures correct `valid_out` timing.

---

## Module: block1

- Operates on 1 input pair (32-bit signed)
- Computes:
  - `top - bottom`
  - `bottom × cosine_coefficient`
- Scales result
- Produces two outputs (sum and difference)

---

## Module: block2

- Processes 2 input pairs simultaneously
- Performs cross subtraction:
  - `top_0 - bottom_1`
  - `top_1 - bottom_0`
- Multiplies each bottom input
- Produces 4 outputs

---

## Module: block3

- Processes 4 paired inputs
- Mirrored subtraction:
  - `top_0 - bottom_3`
  - `top_1 - bottom_2`
- Cosine multiplication and scaling
- Produces 8 outputs

---

# Cosine Coefficients

- `C_PI4 = 16'sd362` (2cos(pi/4) = 1.4142135624)
- `C_PI8 = 16'sd473` (2cos(pi/8) = 1.8477590650)
- `C_3PI8 = 16'sd196` (2cos(3pi/8) = 0.7653668647)
- `C_PI16 = 16'sd502` (2cos(pi/16) = 1.9615705608)
- `C_3PI16 = 16'sd426` (2cos(3pi/16) = 1.6629392246)
- `C_5PI16 = 16'sd284` (2cos(5pi/16) = 1.1111404660)
- `C_7PI16 = 16'sd100` (2cos(7pi/16) = 0.3901806440)


---

# Flowchart of the Algorithm

![Flowchart of the Algorithm](images/RTL_Rumble.png)

---

### Summary

**Total On-Chip Power:** 0.186 W  
- Dynamic: 0.080 W (43%)
- Device Static: 0.106 W (57%)

**Timing**
- Worst Negative Slack (WNS): 0.884 ns
- All user-specified timing constraints met.

---

# Testbench and Verification

### Clock & Reset
- 10 ns clock
- Reset clears pipeline and FSM

### Operation

1. Load 8 input pairs sequentially
2. Wait for 4-stage pipeline
3. Monitor `output_en`
4. Convert Q8 fixed-point to floating point (divide by 256.0)

### Optimization

Instead of reordering outputs using memory:

- Outputs transmitted in natural compute order:
  - X₀ & X₈
  - X₄ & X₁₂
  - etc.
- Index mapping via lookup tables:
  - `idx_a`
  - `idx_b`

### Clock Cycles

Expected: 20 cycles  
Actual: 23 cycles  

Extra 3 cycles due to:
- Nonblocking assignments
- `valid_in` / `valid_out` latency

---

# Simulation Output

```bash
Time: 185000 | X[0] = 176.000000 | X[8] = -4.000000
Time: 195000 | X[4] = 5.171875 | X[12] = 10.828125
Time: 205000 | X[2] = -81.011719 | X[6] = -6.582031
Time: 215000 | X[10] = 2.027344 | X[14] = -10.433594
Time: 225000 | X[1] = -8.375000 | X[3] = -22.664062
Time: 235000 | X[5] = -8.992188 | X[7] = 1.406250
Time: 245000 | X[9] = 5.714844 | X[11] = -15.925781
Time: 255000 | X[13] = 3.039062 | X[15] = 13.796875
```

### Simulation Waveform

![Simulation Waveform](images/waveform.png)

---

# Registers, Adders & Subtractor Counts

| Pipeline Stage | Logic Description | Adders | Subtractors | Multipliers | 32-bit Pipeline Registers |
|---------------|-------------------|--------|-------------|------------|--------------------------|
| Stage 1 | 16-point raw add/sub | 8 | 8 | 0 | 16 |
| Stage 2 | 8-point raw add/sub | 8 | 12 | 4 | 16 |
| Stage 3 | 4-point raw add/sub | 8 | 14 | 6 | 16 |
| Stage 4 | 2-point raw add/sub | 8 | 15 | 7 | 16 |
| **Datapath Totals** | — | **32** | **49** | **17** | **64** |

---
