# Adaptive UART with Automatic Baud-Rate Detection (Basys 3 FPGA)

A divider-free adaptive UART transceiver in Verilog HDL for the Digilent Basys 3 (AMD/Xilinx Artix-7 XC7A35T, 100 MHz). The receiver learns the baud rate from a single training character (`0x55`, ASCII `U`), so no hardcoded clock divider, DSP block or hardware divider is needed.

> Paper: *Design and Implementation of an Adaptive UART with Automatic Baud-Rate Detection on Basys 3 FPGA* — Divya Pragada, Tejasvi Jadhav, Amruta Gurav, Kashish Chourasiya, Anuradha Joshi (Vidyalankar Institute of Technology, Mumbai).

## How it works

1. `0x55` (`01010101`) makes `rx` alternate 0/1, so every falling-edge interval is exactly 2 bit periods.
2. The detector counts 100 MHz clock cycles across **4 consecutive falling edges** (8 bit periods):

   `N_total = 8 × (f_clk / Baud)`

3. The 16× oversampling divisor is computed with a rounded right shift in one clock cycle:

   `baud_div = (N_total + 64) >> 7`

4. `baud_locked` is asserted and `baud_div` is latched. The baud generator then supplies a 16× RX strobe (`rx_enb`) and a 1× TX strobe (`tx_enb`).
5. The core stays in reset (`uart_rst = rst | ~uart_enable`) until `baud_locked` is high **and** `rx` returns to idle, so the training byte's stop bit is not mistaken for a start bit.
6. After that, every received byte is echoed back (loopback) and shown on the LEDs and 7-segment display.

## Architecture

| Module | Role |
|---|---|
| `adaptive_uart_top` | Top level, wires everything together |
| `auto_baud_detector` | 2-stage synchronizer, falling-edge detector, 4-interval accumulator, divisor calculation |
| `baud_rate_generator` | 16× RX strobe and 1× TX strobe from `baud_div` |
| `uart_receiver` | FSM: `start_state` → `data_out_state` → `stop_state`; start-bit qualification over 16 samples, data latched at midpoint (`sample == 8`) |
| `transmitter` | FSM: `idle_state` → `start_state` → `data_state` → `stop_state` |
| `seg7_display` | Multiplexed 7-segment driver (byte in hex) |

## Repository structure

```
.
├── rtl/
│   ├── adaptive_uart_top.v
│   ├── auto_baud_detector.v
│   ├── baud_rate_generator.v
│   ├── uart_receiver.v
│   ├── transmitter.v
│   └── seg7_display.v
├── sim/
│   └── tb_adaptive_uart_top.v
├── constraints/
│   └── basys3.xdc
├── docs/
│   ├── ADAPTIVE_UART.pdf
│   └── figures/
└── README.md
```

## Board I/O

| Signal | Function |
|---|---|
| `rx` / `tx` | USB-UART bridge (appears as a COM port on the PC) |
| `LD15` | Baud rate locked |
| `LD7–LD0` | Last received byte |
| 7-segment display | Last received byte in hexadecimal |

## Getting started

1. Open Vivado and create a project for part **XC7A35TCPG236-1** (Basys 3).
2. Add the files in `rtl/` as design sources, `constraints/basys3.xdc` as constraints, and `sim/` as simulation sources.
3. Run synthesis, implementation, and generate the bitstream; program the board.
4. Open a serial terminal (the paper used Docklight V2.4): select the board's COM port, set the desired baud rate, **8-N-1**.
5. Send `U` (`0x55`) first. `LD15` lights up and nothing is echoed.
6. Send any other characters (for example `A`, `B`, `F`). Each is echoed back unchanged.

## Results

| Baud rate | `baud_div` | Result |
|---|---|---|
| 4800 | 1302 | Locked; first echo showed one extra non-printable character (single anomaly, under investigation) |
| 14400 | 434 | Locked; all echoes correct |
| 115200 | 54 | Locked; all echoes correct |

- Resource use on Basys 3: **164 Slice LUTs, 128 flip-flops**, no DSP blocks.
- Quantization error stays below 0.5% from 4800 to 230400 baud.

## Limitations

- The baud rate is learned once after reset; changing it needs a reset and a new `0x55` byte.
- If the first byte after reset is not `0x55`, the design locks onto a wrong divisor without warning.
- Above 230400 baud the integer divisor gets coarse (e.g. 460800 baud: ideal 13.56, used 14) and would need a fractional divider.

## Future work

- Detect data width (7/8-bit) and parity automatically
- Continuous drift compensation with a fractional rate accumulator
- Dual-clock BRAM FIFOs for high-throughput bursts
- ASIC synthesis with a standard-cell library (e.g. 180 nm CMOS)

## Authors

Divya Pragada, Tejasvi Jadhav, Amruta Gurav, Kashish Chourasiya — Department of Electronics and Telecommunication, Vidyalankar Institute of Technology, Mumbai.
Guide: Anuradha Joshi.

## License

Add a license of your choice (MIT is common for academic HDL projects).
