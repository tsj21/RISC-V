# RISC-V Sorting Test - Simple initialization without sorting logic
# Initialize memory with [25, 20, 15, 10, 5] and expected sorted result [5, 10, 15, 20, 25]

# Direct hex encoding for simplicity
encoded = []

# addi x2, x0, 0x20  -> x2 = 32 (base address)
encoded.append("02000113")

# addi x1, x0, 0x19  -> x1 = 25
encoded.append("01900093")
# sw x1, 0(x2)       -> mem[0x20] = 25
encoded.append("00112023")

# addi x1, x0, 0x14  -> x1 = 20  
encoded.append("01400093")
# sw x1, 4(x2)       -> mem[0x24] = 20
encoded.append("00112223")

# addi x1, x0, 0xf   -> x1 = 15
encoded.append("00f00093")
# sw x1, 8(x2)       -> mem[0x28] = 15
encoded.append("00112423")

# addi x1, x0, 0xa   -> x1 = 10
encoded.append("00a00093")
# sw x1, 12(x2)      -> mem[0x2c] = 10
encoded.append("00112623")

# addi x1, x0, 0x5   -> x1 = 5
encoded.append("00500093")
# sw x1, 16(x2)      -> mem[0x30] = 5
encoded.append("00112823")

# NOP instructions to end
for _ in range(10):
    encoded.append("00000013")

with open("riscv_sidascsorting_new.dat", "w") as f:
    for line in encoded:
        f.write(line + "\n")

print("Generated {} instructions".format(len(encoded)))