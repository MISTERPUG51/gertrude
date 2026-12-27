Note: I'm already playing around with ideas for a new homebrew computer project in my head, so this one probably wont see much work aside from some testing and maybe a hardware revision or two.
# Gertrude
Gertrude is a TTL-based computer with no CPU. It is based on [Ben Eater's 8-bit CPU project](https://eater.net/8bit), but I added a lot of stuff to it. Some of the things I added include a 16-bit memory address space, multiple registers, and a stack pointer.

Most people think "Gertrude" is an ugly name. Since this computer is slow, expensive, and just overall a very inefficient design, I thought the name was perfect for it.

The breadboard version of this computer works. Since I made the schematics after building it, I do not know if the schematics are actually functional and free from mistakes. I also have not tested the PCBs yet. Once I order the PCBs and assemble everything, hopefully it all works. Until then, I cannot guarantee that the schematics and gerber files in this repository are functional and accurate.


## Overview of registers
### A register (accumulator)
The accumulator is an 8-bit register comprised of two 74LS173s. A 74LS245 buffer IC is used to connect the accumulator output to the data bus. The accumulator is where the result of most ALU operations are stored.
### B register (operand)
The B register is an 8-bit register comprised of two 74LS173s. A 74LS245 buffer IC is used to connect the B register output to the data bus. This register is mostly used to store an operand for use with an ALU operation.
### Sum register
The sum register is an 8-bit read-only register. More information about this register can be found in the section about the ALU.
### C/D registers
The C and D registers are identical to the A and B registers, but they are not connected to the ALU. These registers are usually used to temporarily store a memory address during execution of certain instructions.
### Memory Address Registers
There are two memory address registers, MAR1 and MAR2. MAR1 and MAR2 are identical to the A, B, C, and D registers. These two 8-bit registers are used to store a 16-bit memory address. MAR1 holds the low byte, and MAR2 holds the high byte. When reading data from memory, the computer uses these registers to control which byte is being accessed.
### Instruction register
The instruction register is an 8-bit comprised of two 74LS173s. Unlike other registers, this register is write-only (the contents cannot be put out on the data bus). The output of this register is fed directly into the control logic.
### Program counter
The program counter is a 16-bit counter. It is made of 4 74LS161 counters. Each byte is treated like a normal register. PC1 is the low byte, and PC2 is the high byte. The program counter is used to keep track of where the computer is in a program. During a jump instruction, the program counter is loaded with a new memory address.
### Output register
The output register is a write-only 8-bit register comprised of two 74LS173s. The outputs of the '173s are connected to 4 7-segment displays through some additional circuitry. The logic that drives the displays is almost identical to Ben Eater's original design.
### Stack Pointer
The stack pointer is an 8-bit register comprised of two 74LS169 counters. It can be written to directly, or it can increment and decrement the current value. This register is used to hold the stack pointer.
### Index register
The index register is identical to the stack pointer, but it does not have a dedicated purpose. You are free to use this register in programs however you want.

## Arithmetic Logic Unit (ALU)
Gertrude's ALU is probably the most complex part of the computer. I could have built it with a couple 74LS181 ALU chips, but I decided to go the much more complicated route.
### Adding, subtracting, and using the flags
To add and subtract bytes, Gertrude uses two 74LS283 4-bit adders, and two 74LS86 XOR gates. The accumulator output is connected directly to the A inputs of the adders. The B inputs are connected to the outputs of the 74LS86 XOR gates. The A inputs of the XOR gates are connected to the B register. The B inputs are all connected to the subtract signal. When the subtract signal goes high, the data coming from the B register is inverted before entering the adders. The subtract signal is also connected to the Carry In pin on the lower adder.

The outputs of the 74LS283 adders are treated as one 8-bit read-only register (the sum register). They are connected to the data bus through a 74LS245 buffer.
#### Adding a byte to the accumulator
When adding a value to the accumulator, Gertrude does 2 steps:
1. Load the operand into the B register.
2. Store the SUM register into the accumulator while keeping the subtract signal inactive. The flags are updated during the same clock cycle.
#### Subtracting a byte from the accumulator
When subtracting a byte from the accumulator, Gertrude does 2 steps, just like adding:
1. Load the operand into the B register.
2. Store the SUM register into the accumulator while keeping the subtract signal active. Just like adding, the flags are updated during the same clock cycle.

#### ALU flags
The flags register is a 4-bit register built from a single 74LS173. It cannot be read or written to using the data bus, so that's why it isn't listed in the "Overview of registers" section above. Bit 0 is the carry flag, and bit 1 is the zero flag. Bits 3 and 4 are unused. During ADD and SUBTRACT instructions (and a few others), the flags are updated.

##### Carry flag
The input for the carry flag on the flags register is connected directly to the Carry Out signal from the high adder in the ALU.
##### Zero flag
The zero flag is active if the value in the SUM register was equal to zero when the flags were last updated. Gertrude checks if the SUM is zero by using 4 NOR gates and two AND gates. The output of the final AND gate (which represents whether the SUM is zero) is fed into the input for the zero flag on the flags register.

### Additional ALU functions (OR, AND, ROL, ROR, XOR, NOT)
#### OR
Gertrude uses two 74LS32 quad OR gate ICs to OR the accumulator and the B register. The outputs of these gates are connected to the data bus through a 74LS245 buffer.
#### AND
Two 74LS08 quad AND gates are used to AND the accumulator with the B register. The outputs of these gates are connected through the data bus through a 74LS245 buffer.
#### Rotate left (ROL)
To rotate the accumulator left, the accumulator is connected to the data bus through a 74LS245 buffer. The inputs to the buffer are shifted so that the output will always be the same as the accumulator shifted left by 1 bit.
#### Rotate right (ROR)
To rotate the accumulator right, the accumulator is connected to the data bus through a 74LS245 buffer. The inputs to the buffer are shifted so that the output will always be the same as the accumulator shifted right by 1 bit.
#### XOR
Gertrude uses two 74LS86 quad XOR gates to XOR the accumulator with the B register. The outputs of these gates are connected to the data bus through a 74LS245 buffer.
#### NOT
Gertrude does not have any dedicated hardware to invert the accumulator. Instead, the accumulator can be inverted by loading the B register with 0xFF and XORing the accumulator with the B register.

## System Memory
Gertrude can address up to 64KiB (65,536 bytes) using the combined 16 bits of MAR1 and MAR2. The memory can be read from or written to using two control signals: Memory IN (active high) and Memory OUT (active low).
This is the current memory map:
|Address range|Contents       |
|-------------|---------------|
|0000-1FFF    |ROM            |
|2000-3FFF    |ROM (duplicate)|
|4000-5FFF    |ROM (duplicate)|
|6000-7FFF    |ROM (duplicate)|
|8000-FEFF    |RAM (WRAM)     |
|FF00-FFFF    |RAM (stack)    |

The ROM is an AT28C64B 8KiB EEPROM, and the RAM is a CY62256 32KiB SRAM. Because of the way I have the address decoding set up, the EEPROM occupies half of the address space despite only holding a quarter of that data.

### Control signal wiring/address decoding circuitry
The Memory OUT (active low) signal is connected directly to the active low Output Enable signals on both the EEPROM and the SRAM. The Memory IN (active high) signal is connected to the input of a NAND gate. The other input of the gate is connected to the system clock. The output of the NAND gate is fed into the active low Write Enable pin on the SRAM. The A15 line from the memory address (bit 7 of MAR2) is connected to the active low Chip Enable input on the EEPROM. An inverted copy of A15 is connected to the active low Chip Select input on the SRAM.

## Control logic
The control logic drives all 48 (I told you this design was inefficient!) of Gertrude's control signals.
### Microinstruction counter
The microinstruction counter consists of a single 74LS161 4-bit counter. It determines which step of the current instruction is being executed. This counter increments every clock cycle on the falling edge of the clock (the rising edge of the inverted clock signal).
### Instruction register
This register holds the current instruction. More on this register can be found above in the "Overview of Registers" section.
### Microcode decoding
Three EEPROMs (2 AT28C256s and 1 AT28C64B) are used to drive the 48-bit control word. The address for the EEPROMs is determined by the flags, the microinstruction counter, and the instruction register.
|Bit|Source    |
|---|----------|
|A0 |S0        |
|A1 |S1        |
|A2 |S4        |
|A3 |S3        |
|A4 |INS0      |
|A5 |INS1      |
|A6 |INS2      |
|A7 |INS3      |
|A8 |INS4      |
|A9 |INS5      |
|A10|INS6      |
|A11|INS7      |
|A12|Zero flag |
|A13|Carry flag|

S0-S3 = microinstruction/step counter bits, INS0-7 = instruction bits

Since these three EEPROMs only give 24 outputs, some additional circuitry is required in order for them to drive 48 control signals. Each nibble of the first EEPROM output is used to select one control signal. This is achieved by using 4 74LS138 decoder ICs. Each pair of decoders decodes one nibble from the EEPROM. The lower nibble is used to select a register to output to the data bus, and the high nibble is used to select a register to load from the data bus. This allows the first EEPROM to drive 32 control signals, with 2 active at any given time. EEPROMs 2 and 3 are connected directly to control signals.

All of the signals that come out of the decoders and EEPROMs 2 and 3 are active low. Control signals that need to be active high (like the Memory IN signal) are fed into inverters (except for the HALT signal, which I'll explain later).

Below are tables for all of the control signals. In the first table, all signals are active low unless otherwise specified.
#### EEPROM 1

|Register #|High nibble (IN)    |Low nibble (OUT)|
|----------|--------------------|----------------|
|0         |Accumulator         |Accumulator     |
|1         |B register          |B register      |
|2         |C register          |C register      |
|3         |Output register     |SUM register    |
|4         |MAR1                |MAR1            |
|5         |MAR2                |MAR2            |
|6         |Memory (active high)|Memory          |
|7         |PC1                 |PC1             |
|8         |PC2                 |PC2             |
|9         |D register          |D register      |
|A         |Instruction register|OR (ALU)        |
|B         |Stack pointer       |AND (ALU)       |
|C         |Index register      |ROL (ALU)       |
|D         |Unused              |ROR (ALU)       |
|E         |Unused              |XOR (ALU)       |
|F         |NONE                |NONE            |

#### EEPROM 2

|Bit #|Control signal               |Active           |
|-----|-----------------------------|-----------------|
|0    |Halt                         |High             |
|1    |Subtract                     |High             |
|2    |Program counter enable       |High             |
|3    |Flags IN                     |Low              |
|4    |Index/Stack Pointer Direction|High=Down, Low=Up|
|5    |Index register count enable  |High             |
|6    |Stack pointer count enable   |High             |
|7    |Unused                       |N/A              |

#### EEPROM 3
|Bit #|Control signal    |Active|
|-----|------------------|------|
|0    |Index register OUT|Low   |
|1    |Stack pointer OUT |Low   |
|2    |Unused            |N/A   |
|3    |Unused            |N/A   |
|4    |Unused            |N/A   |
|5    |Input A OUT       |Low   |
|6    |Input B OUT       |Low   |
|7    |Unused            |N/A   |

#### Halt signal
The halt signal is an active high signal, but it is not connected to an inverter. Connecting the halt signal to the clock module through an inverter kept causing all sorts of strange behavior because the EEPROM would output some noise on the signal between microinstructions. To fix this, I used a 74LS74 D latch to latch the halt signal on the rising edge of the clock. No inverter is needed because the 74LS74 has an inverted output pin in addition to the normal output.

## Module Bus
The PCB version of Gertrude is made up of multiple modules which are connected together with a backplane. The bus on the backplane which connects all of the modules together is called the module bus. The module bus is 64 pins.

|Pin #|Signal             |Pin #|Signal                                           |
|-----|-------------------|-----|-------------------------------------------------|
|1    |5V                 |33   |PC2 OUT                                          |
|2    |5V                 |34   |D OUT                                            |
|3    |GND                |35   |OR OUT                                           |
|4    |GND                |36   |AND OUT                                          |
|5    |Reset (active high)|37   |ROL OUT                                          |
|6    |Reset (active low) |38   |ROR OUT                                          |
|7    |Clock (active high)|39   |XOR OUT                                          |
|8    |Clock (active low) |40   |Do not use                                       |
|9    |A IN               |41   |Halt                                             |
|10   |B IN               |42   |Subtract                                         |
|11   |C IN               |43   |Program counter enable                           |
|12   |OUTPUT IN          |44   |Flags IN                                         |
|13   |MAR1 IN            |45   |Index/Stack pointer direction (low=up, high=down)|
|14   |MAR2 IN            |46   |Index count enable                               |
|15   |Memory IN          |47   |Stack pointer count enable                       |
|16   |PC1 IN             |48   |Unused                                           |
|17   |PC2 IN             |49   |Index OUT                                        |
|18   |D IN               |50   |Stack pointer OUT                                |
|19   |Instruction IN     |51   |Unused                                           |
|20   |Stack pointer IN   |52   |Unused                                           |
|21   |Index IN           |53   |Unused                                           |
|22   |Unused             |54   |Input A OUT                                      |
|23   |Unused             |55   |Input B OUT                                      |
|24   |Do not use         |56   |Unused                                           |
|25   |A OUT              |57   |Data bus (D0)                                    |
|26   |B OUT              |58   |Data bus (D1)                                    |
|27   |C OUT              |59   |Data bus (D2)                                    |
|28   |Sum OUT            |60   |Data bus (D3)                                    |
|29   |MAR1 OUT           |61   |Data bus (D4)                                    |
|30   |MAR2 OUT           |62   |Data bus (D5)                                    |
|31   |Memory OUT         |63   |Data bus (D6)                                    |
|32   |PC1 OUT            |64   |Data bus (D7)                                    |

## Instructions



| Opcode | Instruction | Description |
| :---- | :---- | :---- |
| 00 | LDAB | Load A (accumulator) from next byte |
| 01 | LDBB | Load B from next byte |
| 02 | LDXB | Load X (index register) from next byte |
| 03 | LDSB | Load S (stack pointer) from next byte |
| 04 | LDAM | Load A (accumulator) from memory location |
| 05 | LDBM | Load B from memory location |
| 06 | LDXM | Load X (index register) from memory location |
| 07 | LDSM | Load S (stack pointer) from memory location |
| 08 | ADD | Store A+B in A (updates flags) |
| 09 | SUB | Store A-B in A (updates flags) |
| 0A | OR | Store A\|B in A |
| 0B | AND | Store A\&B in A |
| 0C | ROL | Rotate A left |
| 0D | ROR | Rotate A right |
| 0E | XOR | Store A^B in A |
| 0F | NOT | Store A\~ in A (overwrites B register) |
| 10 | CSUB | Update flags for result of A-B, but accumulator does not change |
| 11 | STA | Store A (accumulator) to memory location |
| 12 | STB | Store B to memory location |
| 13 | STX | Store X (index register) to memory location |
| 14 | STS | Store S (stack pointer) to memory location |
| 15 | STIA | Store input register A to memory location |
| 16 | STIB | Store input register B to memory location |
| 17 | OUTA | Output A |
| 18 | OUTB | Output B |
| 19 | OUTX | Output X |
| 1A | OUTS | Output S |
| 1B | PUSA* | Push A onto stack |
| 1C | PUSB* | Push B onto stack |
| 1D | PUSX* | Push X onto stack |
| 1E | PUSS* | Push S onto stack |
| 1F | PUIA* | Push input register A onto stack |
| 20 | PUIB* | Push input register B onto stack |
| 21 | POPA* | Pop A off of stack |
| 22 | POPB* | Pop B off of stack |
| 23 | POPX* | Pop X off of stack |
| 24 | POPS* | Pop S off of stack |
| 25 | INC | Increment X |
| 26 | DEC | Decrement X |
| 27 | JMP | Jump to memory location |
| 28 | JMPZ | Jump to memory location if zero flag is set|
| 29 | JMPC | Jump to memory location if carry flag is set|
| 2A | HALT | Halt computer |

*Not implemented yet


## Programming the Computer
Enough yapping about how it works. How do you program it? You can program this computer in multiple ways:
1. Spend an entire week writing a simple program using a hex editor and the opcodes in the table above, bang your head against a wall, cry into a pillow, and come to the realization that you just wasted an entire week and still don't have a good program. (not recommended)
2. Write programs in assembly with [customasm](https://github.com/hlorenzi/customasm) and copy the contents of programs/asm/template.asm to the beginning of your program. (recommended)
