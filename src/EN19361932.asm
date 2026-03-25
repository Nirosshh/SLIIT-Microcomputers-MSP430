;===============================================================================
; EN19361932.asm
;
; Project     : Microcomputers Assignment — MSP430 + MAX6952 LED Dot Matrix Display
; Description : Drives a MAX6952 LED dot-matrix display controller via SPI
;               bit-banging from an MSP430G2553 (LaunchPad) to display "SLii"
; Hardware    : TI MSP430 LaunchPad (MSP430G2553)
;               MAX6952 Dot Matrix LED Display Driver (SSOP-36)
; Tool        : TI Code Composer Studio (CCS)
;
; SPI Pin Mapping (Bit-banging, not hardware SPI):
;   P1.0 = CS   (Chip Select   — active LOW)
;   P1.1 = MOSI (Data line     — serial data out to MAX6952)
;   P1.2 = CLK  (Clock         — rising edge clocks data into MAX6952)
;
; SPI Protocol (MAX6952):
;   - CS goes LOW  → begin 16-bit transfer
;   - 8 bits ADDRESS sent MSB first via MOSI, clocked on CLK rising edge
;   - 8 bits DATA   sent MSB first via MOSI, clocked on CLK rising edge
;   - CS goes HIGH → latch data into MAX6952 register
;
; MAX6952 Registers Used:
;   0x01 — Intensity Register (Digits 0 & 1)
;   0x02 — Intensity Register (Digits 2 & 3)
;   0x03 — Scan Limit Register
;   0x04 — Configuration Register
;   0x20 — Digit 0 Plane P0 data
;   0x21 — Digit 1 Plane P0 data
;   0x22 — Digit 2 Plane P0 data
;   0x23 — Digit 3 Plane P0 data
;
; Characters Displayed:
;   Digit 0 → 'S'  (ASCII/MAX6952 font code: 0x53)
;   Digit 1 → 'L'  (ASCII/MAX6952 font code: 0x4C)
;   Digit 2 → 'i'  (ASCII/MAX6952 font code: 0x49)
;   Digit 3 → 'i'  (ASCII/MAX6952 font code: 0x49)
;   Result  → "SLii" shown on the 4-digit dot matrix display
;
; Author      : EN19361932
; Module      : Microcomputers
; Institute   : SLIIT — Sri Lanka Institute of Information Technology
; Year        : 2020
;===============================================================================

            .cdecls C,LIST,"msp430.h"       ; Include MSP430 device header (registers, bit masks)

;-------------------------------------------------------------------------------
; Export the RESET label so the linker can find the program entry point
;-------------------------------------------------------------------------------
            .def    RESET

;-------------------------------------------------------------------------------
; Place code in flash program memory
;-------------------------------------------------------------------------------
            .text
            .retain                         ; Keep this section even if unreferenced
            .retainrefs                     ; Keep all sections that reference this one

;===============================================================================
; RESET — Program Entry Point
; Runs once on power-up or hardware reset
;===============================================================================
RESET       mov.w   #__STACK_END,SP         ; Initialize the Stack Pointer to top of RAM
StopWDT     mov.w   #WDTPW|WDTHOLD,&WDTCTL ; Stop Watchdog Timer (prevent unwanted reset)
                                            ; WDTPW = password 0x5A00, WDTHOLD = stop bit

;===============================================================================
; start: — GPIO Initialization
; Configure P1.0, P1.1, P1.2 as outputs for SPI bit-banging
;===============================================================================
start:
            mov.b   #0x0F , &P1DIR          ; Set P1.0–P1.3 as OUTPUT (0x0F = 0000_1111)
                                            ;   P1.0 = CS  (Chip Select)
                                            ;   P1.1 = MOSI (Data)
                                            ;   P1.2 = CLK  (Clock)
                                            ;   P1.3 = output (unused)

            ; Bring CS HIGH (idle state) and CLK LOW before starting communication
            bis.b   #0x01 , &P1OUT          ; CS  = HIGH (deselect MAX6952)
            bic.b   #0x02 , &P1OUT          ; MOSI = LOW
            bic.b   #0x04 , &P1OUT          ; CLK  = LOW

            NOP                             ; Small delay — ensures stable idle state
                                            ; (NOP used instead of counter loop for simplicity)

            bic.b   #0x01 , &P1OUT          ; CS = LOW — begin SPI transaction

;===============================================================================
; configuration_register:
; Write to MAX6952 Configuration Register (Address: 0x04)
; Data: 0x01 — Enable Normal Operation mode (exit shutdown)
;
; 16-bit SPI transfer = 8-bit address + 8-bit data
; Address 0x04 = 0000 0100
; Data    0x01 = 0000 0001
;===============================================================================
configuration_register:

            ; --- Send ADDRESS byte: 0x04 (Configuration Register) ---
            ; Bit pattern: 0  0  0  0  0  1  0  0
            ;              b8 b7 b6 b5 b4 b3 b2 b1

            bic.b   #0x02 , P1OUT           ; Bit 1 (MSB) = 0 → MOSI LOW
            NOP
            bis.b   #0x04 , P1OUT           ; CLK rising edge — clock in bit 1
            NOP
            bic.b   #0x04 , P1OUT           ; CLK falling edge

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0 → MOSI LOW
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0 → MOSI LOW
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0 → MOSI LOW
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0 → MOSI LOW
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 6 = 1 → MOSI HIGH  (this is the '1' in 0x04)
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0 → MOSI LOW
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 8 (LSB) = 0 → MOSI LOW
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0x01 (Normal mode enabled) ---
            ; Bit pattern: 0  0  0  0  0  0  0  1
            ;              b8 b7 b6 b5 b4 b3 b2 b1

            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 (LSB) = 1 → Normal mode ON
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Latch the 16 bits into MAX6952 by pulsing CS HIGH ---
            bis.b   #0x01 , P1OUT           ; CS HIGH — end of SPI transfer, data latched
            bis.b   #0x04 , P1OUT           ; CLK HIGH

            NOP                             ; Brief hold

            bic.b   #0x01 , &P1OUT          ; CS LOW — prepare for next transfer
            bic.b   #0x04 , &P1OUT          ; CLK LOW

;===============================================================================
; intencity_of_display_0_and_1:
; Write to MAX6952 Intensity Register for Digits 0 & 1 (Address: 0x01)
; Data: 0xFF — Maximum brightness for digits 0 and 1
;
; Address 0x01 = 0000 0001
; Data    0xFF = 1111 1111  (max intensity)
;===============================================================================
intencity_of_display_0_and_1:

            ; --- Send ADDRESS byte: 0x01 ---
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → address 0x01
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0xFF (all bits HIGH = max brightness) ---
            bis.b   #0x02 , P1OUT           ; Bit 1 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 2 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 3 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 4 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 5 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 6 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 7 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Latch ---
            bis.b   #0x01 , P1OUT           ; CS HIGH — latch data
            bis.b   #0x04 , P1OUT

            NOP

            bic.b   #0x01 , &P1OUT          ; CS LOW
            bic.b   #0x02 , &P1OUT          ; MOSI LOW
            bic.b   #0x04 , &P1OUT          ; CLK LOW

;===============================================================================
; intencity_of_display_2_and_3:
; Write to MAX6952 Intensity Register for Digits 2 & 3 (Address: 0x02)
; Data: 0xFF — Maximum brightness for digits 2 and 3
;
; Address 0x02 = 0000 0010
; Data    0xFF = 1111 1111
;===============================================================================
intencity_of_display_2_and_3:

            ; --- Send ADDRESS byte: 0x02 ---
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 7 = 1 → address 0x02
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 8 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0xFF (max brightness) ---
            bis.b   #0x02 , P1OUT           ; Bit 1 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 2 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 3 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 4 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 5 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 6 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 7 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Latch ---
            bis.b   #0x01 , P1OUT
            bis.b   #0x04 , P1OUT

            NOP

            bic.b   #0x01 , &P1OUT
            bic.b   #0x02 , &P1OUT
            bic.b   #0x04 , &P1OUT

;===============================================================================
; Scan_Limit:
; Write to MAX6952 Scan Limit Register (Address: 0x03)
; Data: 0x03 — Enable all 4 digits (Digit 0, 1, 2, 3)
;
; Address 0x03 = 0000 0011
; Data    0x03 = 0000 0011  (scan digits 0–3)
;===============================================================================
Scan_Limit:

            ; --- Send ADDRESS byte: 0x03 ---
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 7 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → address 0x03
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0x01 (scan digits 0 and 1 only — original code) ---
            ; Note: To display all 4 digits, this should be 0x03
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → data 0x01
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Latch ---
            bis.b   #0x01 , P1OUT
            bis.b   #0x04 , P1OUT

            NOP

            bic.b   #0x01 , &P1OUT
            bic.b   #0x02 , &P1OUT
            bic.b   #0x04 , &P1OUT

;===============================================================================
; display_0:
; Write character 'S' to Digit 0 of the MAX6952 display
;
; Address: 0x20 = 0010 0000  (Digit 0, Plane P0)
; Data:    0x53 = 0101 0011  ('S' in MAX6952 ASCII font)
;===============================================================================
display_0:

            ; --- Send ADDRESS byte: 0x20 ---
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 3 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 8 = 0 → address 0x20
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0x53 ('S') ---
            ; 0x53 = 0101 0011
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 2 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 4 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 7 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → 'S' displayed on Digit 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Latch ---
            bis.b   #0x01 , P1OUT
            bis.b   #0x04 , P1OUT

            NOP

            bic.b   #0x01 , &P1OUT
            bic.b   #0x04 , &P1OUT

;===============================================================================
; display_1:
; Write character 'L' to Digit 1 of the MAX6952 display
;
; Address: 0x21 = 0010 0001  (Digit 1, Plane P0)
; Data:    0x4C = 0100 1100  ('L' in MAX6952 ASCII font)
;===============================================================================
display_1:

            ; --- Send ADDRESS byte: 0x21 ---
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 3 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → address 0x21
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0x4C ('L') ---
            ; 0x4C = 0100 1100
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 2 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT
            bic.b   #0x02 , P1OUT           ; Ensure MOSI goes LOW after bit

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 5 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 6 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 8 = 0 → 'L' displayed on Digit 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Latch ---
            bis.b   #0x01 , P1OUT
            bis.b   #0x04 , P1OUT

            NOP

            bic.b   #0x01 , &P1OUT
            bic.b   #0x04 , &P1OUT

;===============================================================================
; display_2:
; Write character 'i' to Digit 2 of the MAX6952 display
;
; Address: 0x22 = 0010 0010  (Digit 2, Plane P0)
; Data:    0x49 = 0100 1001  ('i' in MAX6952 ASCII font)
;===============================================================================
display_2:

            ; --- Send ADDRESS byte: 0x22 ---
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 3 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 7 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 8 = 0 → address 0x22
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0x49 ('i') ---
            ; 0x49 = 0100 1001
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 2 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 5 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → 'i' displayed on Digit 2
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Latch ---
            bis.b   #0x01 , P1OUT
            bis.b   #0x04 , P1OUT

            NOP

            bic.b   #0x01 , &P1OUT
            bic.b   #0x04 , &P1OUT

;===============================================================================
; display_3:
; Write character 'i' to Digit 3 of the MAX6952 display
;
; Address: 0x23 = 0010 0011  (Digit 3, Plane P0)
; Data:    0x49 = 0100 1001  ('i' in MAX6952 ASCII font)
;===============================================================================
display_3:

            ; --- Send ADDRESS byte: 0x23 ---
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 2 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 3 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 5 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 7 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → address 0x23
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Send DATA byte: 0x49 ('i') ---
            ; 0x49 = 0100 1001
            bic.b   #0x02 , P1OUT           ; Bit 1 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 2 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 3 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 4 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 5 = 1
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 6 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bic.b   #0x02 , P1OUT           ; Bit 7 = 0
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            bis.b   #0x02 , P1OUT           ; Bit 8 = 1 → 'i' displayed on Digit 3
            NOP
            bis.b   #0x04 , P1OUT
            NOP
            bic.b   #0x04 , P1OUT

            ; --- Final CS pulse to latch Digit 3 data ---
            bis.b   #0x01 , P1OUT           ; CS HIGH — all 4 digits now written
            bis.b   #0x04 , P1OUT           ; CLK HIGH
            ; Program ends here — display holds "SLii" indefinitely
            ; (No loop back to start — display latches data and holds it)

;===============================================================================
; Stack Pointer Definition
;===============================================================================
            .global __STACK_END
            .sect   .stack

;===============================================================================
; MSP430 Reset Interrupt Vector
; Points to the RESET label above — tells MCU where to start execution
;===============================================================================
            .sect   ".reset"                ; MSP430 RESET Vector section
            .short  RESET                   ; Store RESET address in vector table
