# Systemverilog-uart-tx
A parameterizable UART transmitter written in SystemVerilog for FPGA applications.
# UART Transmitter (SystemVerilog)

## Overview

This project implements a **UART (Universal Asynchronous Receiver/Transmitter) transmitter** in **SystemVerilog** for FPGA devices. It includes a configurable UART transmitter module and a simple top-level example that periodically transmits an incrementing 8-bit counter over the serial interface.

The design is intended for learning digital design, FPGA development, and serial communication.

---

## Features

* Written entirely in **SystemVerilog**
* Configurable system clock frequency
* Configurable UART baud rate
* 8-bit data transmission (LSB first)
* One start bit and one stop bit
* Four-state finite state machine (FSM)
* Integrated baud-rate generator
* Ready/Busy handshake interface
* Simple FPGA demonstration design

---

## Project Structure

```text
├── uart_tx.sv      // UART transmitter module
├── uart_top.sv     // Example top-level design
└── README.md
```

---

## UART Configuration

| Parameter    | Value      |
| ------------ | ---------- |
| System Clock | 25 MHz     |
| Baud Rate    | 115200 bps |
| Data Bits    | 8          |
| Parity       | None       |
| Stop Bits    | 1          |

Configuration: **8-N-1**

---

## Module Description

### uart_tx.sv

The UART transmitter contains two main blocks:

### Baud Rate Generator

Generates a baud tick every

```
SYS_CLK / BAUD_RATE
```

clock cycles.

For the default configuration:

* System Clock = 25 MHz
* Baud Rate = 115200

the baud divider is approximately:

```
25,000,000 / 115200 ≈ 217
```

Each baud tick advances the transmitter to the next UART bit.

---

### UART FSM

The transmitter uses a four-state finite state machine.

| State | Description                                        |
| ----- | -------------------------------------------------- |
| IDLE  | Waits for `en_tx` while the TX line remains high   |
| SETUP | Waits one baud period before sending the start bit |
| SEND  | Transmits the 8 data bits (LSB first)              |
| STOP  | Sends the stop bit and returns to IDLE             |

The `ready` signal is asserted whenever the transmitter is idle and able to accept new data.

---

## Top-Level Example

`uart_top.sv` demonstrates how to use the UART transmitter.

The design:

* Generates a pulse every **0.5 seconds**
* Increments an 8-bit counter
* Sends the counter value over UART whenever the transmitter is ready

The transmitted sequence is:

```
0x00
0x01
0x02
0x03
...
0xFF
0x00
...
```

---

## Simulation

The UART transmitter can be verified using a SystemVerilog testbench by:

* Applying a reset
* Driving `en_tx` for one clock cycle
* Providing a data byte
* Monitoring the `tx` output
* Verifying the UART waveform timing

---

## Synthesis

The design is fully synthesizable and suitable for FPGA implementation.

It has been written using synchronous design practices with:

* `always_ff`
* Enumerated state machines
* Parameterized constants
* Synthesizable SystemVerilog constructs

---

## Future Improvements

Possible enhancements include:

* UART receiver (RX)
* Configurable number of stop bits
* Optional parity generation and checking
* Transmit FIFO
* Receive FIFO
* Configurable data width
* Runtime-selectable baud rate
* Complete UART transceiver (TX + RX)

---

## License

This project is provided for educational purposes. Feel free to modify and use it in your own FPGA projects.

