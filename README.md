# 🖥️ MSP430 + MAX6952 LED Dot Matrix Display — "SLii"

An embedded systems project written in **MSP430 Assembly** that drives a **MAX6952 LED dot-matrix display** to show the text **"SLii"**, implemented as part of the Microcomputers module at SLIIT.

> **Academic Year:** 2020 | **Student ID:** EN19361932

---

## 📋 Project Overview

This project uses **SPI bit-banging** on the TI MSP430G2553 microcontroller (LaunchPad) to communicate with a MAX6952 quad 5×7 LED dot matrix display driver. The program:

1. Configures the MSP430 GPIO pins for SPI communication
2. Initializes the MAX6952 (normal mode, max brightness, scan all 4 digits)
3. Writes the ASCII characters **S**, **L**, **i**, **i** to the four display digits

The display permanently shows **"SLii"** after the program runs.

---

## 🔧 Hardware

| Component | Description |
|---|---|
| **MCU** | TI MSP430G2553 on MSP430 LaunchPad |
| **Display Driver** | Maxim MAX6952 (Quad 5×7 Dot Matrix LED Driver, SSOP-36) |
| **Interface** | SPI (bit-banged via GPIO) |
| **IDE** | TI Code Composer Studio (CCS) |

---

## 📌 Pin Connections

| MSP430 Pin | Signal | MAX6952 Pin | Description |
|---|---|---|---|
| P1.0 | CS   | /CS  | Chip Select (active LOW) |
| P1.1 | MOSI | DIN  | Serial data to MAX6952 |
| P1.2 | CLK  | CLK  | SPI clock (rising edge clocks data) |

---

## 🔄 SPI Protocol

The MAX6952 uses a 16-bit SPI frame:
```
CS goes LOW
→ 8-bit ADDRESS (MSB first, clocked on rising edge of CLK)
→ 8-bit DATA    (MSB first, clocked on rising edge of CLK)
CS goes HIGH  ← data latched into MAX6952 register
```

---

## 🗂️ MAX6952 Register Configuration

| Register | Address | Data Sent | Purpose |
|---|---|---|---|
| Configuration   | 0x04 | 0x01 | Enable Normal Operation mode |
| Intensity (0&1) | 0x01 | 0xFF | Max brightness for Digits 0 & 1 |
| Intensity (2&3) | 0x02 | 0xFF | Max brightness for Digits 2 & 3 |
| Scan Limit      | 0x03 | 0x01 | Enable display scanning |
| Digit 0 (P0)    | 0x20 | 0x53 | Display character **'S'** |
| Digit 1 (P0)    | 0x21 | 0x4C | Display character **'L'** |
| Digit 2 (P0)    | 0x22 | 0x49 | Display character **'i'** |
| Digit 3 (P0)    | 0x23 | 0x49 | Display character **'i'** |

**Final display output: `SLii`**

---

## 🗂️ Project Structure

```
SLIIT-Microcomputers-MSP430/
├── src/
│   └── EN19361932.asm              # Main MSP430 Assembly source (fully commented)
├── images/
│   ├── hardware/                   # Component photos & reference diagrams
│   │   ├── msp430-launchpad-board.png
│   │   ├── max6952-ssop36-package.webp
│   │   ├── led-dot-matrix-display-schematic.png
│   │   └── ic-package-types-reference.jpg
│   ├── datasheet/                  # MAX6952 datasheet screenshots
│   │   ├── max6952-register-address-table.png
│   │   ├── max6952-register-powerup-conditions.png
│   │   ├── max6952-application-circuit.png
│   │   ├── max6952-spi-timing-diagram.png
│   │   ├── max6952-ascii-font-table-1.png
│   │   └── ... (10 images total)
│   ├── simulation/                 # Proteus simulation screenshots
│   │   ├── proteus-msp430-max6952-circuit.png
│   │   ├── proteus-circuit-with-oscilloscope.png
│   │   ├── proteus-display-SLii-output.jpeg
│   │   └── ... (13 images total)
│   └── diagrams/
│       └── handwritten-spi-timing-diagram-cs-din-clk.jpg
└── README.md
```

---

## 📸 Project Images

### Hardware — MSP430 LaunchPad
![MSP430 LaunchPad](images/hardware/msp430-launchpad-board.png)

### MAX6952 Application Circuit (from Datasheet)
![MAX6952 Application Circuit](images/datasheet/max6952-application-circuit.png)

### Proteus Simulation — Full Circuit with Oscilloscope
![Proteus Simulation](images/simulation/proteus-circuit-with-oscilloscope.png)

### Proteus Simulation — MSP430 + MAX6952 + Display
![Circuit Diagram](images/simulation/proteus-msp430-max6952-circuit.png)

### Simulation Output — "SLii" on Dot Matrix Display
![SLii Output](images/simulation/proteus-display-SLii-output.jpeg)

### Handwritten SPI Timing Diagram (CS / DIN / CLK)
![SPI Timing](images/diagrams/handwritten-spi-timing-diagram-cs-din-clk.jpg)

### MAX6952 Register Address Table
![Register Table](images/datasheet/max6952-register-address-table.png)

---

## ▶️ How to Build & Flash

### Prerequisites
- [TI Code Composer Studio (CCS)](https://www.ti.com/tool/CCSTUDIO)
- MSP430 LaunchPad (MSP430G2553)
- MSP430-GCC compiler (bundled with CCS)

### Steps
1. Open CCS → **File → New → CCS Project**
2. Select **MSP430G2553** as the target device
3. Select **Assembly-only** project template
4. Replace the default `.asm` file with `EN19361932.asm`
5. Click **Build** (hammer icon)
6. Connect your LaunchPad via USB
7. Click **Debug** → **Run** to flash and execute

---

## 💡 Key Concepts

- **SPI Bit-banging**: Hardware SPI is not used; instead, each bit is manually toggled on GPIO pins using `bis.b` (bit set) and `bic.b` (bit clear) instructions
- **MSP430 Registers**: `P1DIR` sets pin direction, `P1OUT` sets pin output state
- **Watchdog Timer**: Disabled on startup with `WDTPW|WDTHOLD` to prevent unwanted resets
- **NOP (No Operation)**: Used as minimal timing delays between SPI clock edges
- **MSB-first transmission**: Each byte is sent from the most significant bit down to the least significant bit

---

## 📎 References

- [MAX6952 Datasheet](https://datasheets.maximintegrated.com/en/ds/MAX6952.pdf)
- [MSP430x2xx Family User's Guide (SLAU144)](https://www.ti.com/lit/ug/slau144k/slau144k.pdf)
- TI Code Composer Studio Documentation

---

## 👤 Author

**Student ID:** EN19361932  
**Module:** Microcomputers  
**Institute:** SLIIT — Sri Lanka Institute of Information Technology  
**Year:** 2020
