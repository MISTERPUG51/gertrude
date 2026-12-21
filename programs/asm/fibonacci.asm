#ruledef
{
    ldab {value} => 0x00 @ value`8
    ldbb {value} => 0x01 @ value`8
    ldxb {value} => 0x02 @ value`8
    ldsb {value} => 0x03 @ value`8

    ldam {value} => 0x04 @ value`16
    ldbm {value} => 0x05 @ value`16
    ldxm {value} => 0x06 @ value`16
    ldsm {value} => 0x07 @ value`16

    add => 0x08
    sub => 0x09
    or => 0x0a
    and => 0x0b
    rol => 0x0c
    ror => 0x0d
    xor => 0x0e
    not => 0x0f
    csub => 0x10

    sta {value} => 0x11 @ value`16
    stb {value} => 0x12 @ value`16
    stx {value} => 0x13 @ value`16
    sts {value} => 0x14 @ value`16
    stia {value} => 0x15 @ value`16
    stib {value} => 0x16 @ value`16

    outa => 0x17
    outb => 0x18
    outx => 0x19
    outs => 0x1a

    pusa => 0x1b
    pusb => 0x1c
    pusx => 0x1d
    puss => 0x1e
    puia => 0x1f
    puib => 0x20

    popa => 0x21
    popb => 0x22
    popx => 0x23
    pops => 0x24

    inc => 0x25
    dec => 0x26

    jmp {value} => 0x27 @ value`16
    jmpz {value} => 0x28 @ value`16
    jmpc {value} => 0x29 @ value`16

    halt => 0x2a
}


number_a_memory = 0xfff0
number_b_memory = 0xfff1
number_c_memory = 0xfff2

program_start:
    ldab 0x00
    outa
    sta number_a_memory
    ldab 0x01
    sta number_b_memory

loop:
    ldam number_a_memory
    ldbm number_b_memory
    add
    jmpc program_start
    outa
    sta number_c_memory
    ldam number_b_memory
    sta number_a_memory
    ldam number_c_memory
    sta number_b_memory

    jmp loop
