def encode_addi(rd, rs1, imm):
    opcode = 0b0010011
    funct3 = 0b000
    instr = (imm & 0xFFF) << 20 | (rs1 & 0x1F) << 15 | (funct3 & 0x7) << 12 | (rd & 0x1F) << 7 | opcode
    return f"{instr:08x}"

def encode_sw(rs2, rs1, imm):
    opcode = 0b0100011
    funct3 = 0b010
    imm_hi = (imm >> 5) & 0x1F
    imm_lo = imm & 0x1F
    instr = (imm_hi << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_lo << 7) | opcode
    return f"{instr:08x}"

def encode_lw(rd, rs1, imm):
    opcode = 0b0000011
    funct3 = 0b010
    instr = ((imm & 0xFFF) << 20) | ((rs1 & 0x1F) << 15) | ((funct3 & 0x7) << 12) | ((rd & 0x1F) << 7) | opcode
    return f"{instr:08x}"

def encode_slt(rd, rs1, rs2):
    opcode = 0b0110011
    funct3 = 0b010
    funct7 = 0b0000000
    instr = (funct7 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode
    return f"{instr:08x}"

def encode_beq(rs1, rs2, byte_offset):
    opcode = 0b1100011
    funct3 = 0b000
    imm13 = (byte_offset >> 1) & 0x1FFF
    imm_12 = (imm13 >> 12) & 1
    imm_11 = (imm13 >> 11) & 1
    imm_10_5 = (imm13 >> 5) & 0x3F
    imm_4_1 = (imm13 >> 1) & 0xF
    imm_hi = (imm_12 << 6) | imm_10_5
    imm_lo = (imm_4_1 << 1) | imm_11
    instr = (imm_hi << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_lo << 7) | opcode
    return f"{instr:08x}"

def encode_jal(rd, byte_offset):
    opcode = 0b1101111
    imm = byte_offset & 0x1FFFFF
    imm_20 = (imm >> 20) & 1
    imm_19_12 = (imm >> 12) & 0xFF
    imm_11 = (imm >> 11) & 1
    imm_10_1 = (imm >> 1) & 0x3FF
    instr = (imm_20 << 31) | (imm_10_1 << 21) | (imm_11 << 20) | (imm_19_12 << 12) | (rd << 7) | opcode
    return f"{instr:08x}"

instructions = []

instructions.append(encode_addi(2, 0, 0x20))
instructions.append(encode_addi(1, 0, 25)); instructions.append(encode_sw(1, 2, 0))
instructions.append(encode_addi(1, 0, 5));  instructions.append(encode_sw(1, 2, 4))

instructions.append(encode_lw(6, 2, 0))
instructions.append(encode_lw(7, 2, 4))
instructions.append(encode_slt(8, 7, 6))
noswap_idx = len(instructions)
instructions.append("NOSWAP_BEQ")
instructions.append(encode_sw(7, 2, 0))
instructions.append(encode_sw(6, 2, 4))
next_label = len(instructions)
offset_bytes = (next_label - noswap_idx - 1) * 4
instructions[noswap_idx] = encode_beq(8, 0, offset_bytes)

instructions.append(encode_jal(0, 0))

print("=== Simple Test ===")
for i, instr in enumerate(instructions):
    print(f"{i:2d}: {instr}")

with open("riscv_sidascsorting_sim.dat", "w") as f:
    for instr in instructions:
        f.write(instr + "\n")

print(f"\nTotal: {len(instructions)} instructions")
