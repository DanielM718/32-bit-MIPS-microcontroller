catch {quit -sim}

if {![file isdirectory work]} {
    vlib work
}

# Compile RTL and testbench
foreach source [lsort [glob rtl/*.v]] {
    vlog -sv -work work $source
}

vlog -sv -work work tb/test_CPU.v

# Load simulation
vsim -voptargs=+acc work.test_CPU

set cpu sim:/test_CPU/uut

# CPU Inputs / Outputs
add wave -divider "CPU Inputs / Outputs"
add wave sim:/test_CPU/clk
add wave sim:/test_CPU/rst_n
add wave -radix hex sim:/test_CPU/PC
add wave -radix hex sim:/test_CPU/alu_result

# Instruction Fetch
add wave -divider "Instruction Fetch"
add wave -radix hex $cpu/instruction
add wave $cpu/stall
add wave $cpu/redirect

# Instruction Decode
add wave -divider "Instruction Decode"
add wave -radix hex $cpu/IF_ID_PC
add wave -radix hex $cpu/IF_ID_instruction
add wave -radix hex $cpu/bus_a
add wave -radix hex $cpu/bus_b
add wave -radix unsigned $cpu/write_addr

# Execute
add wave -divider "Execute"
add wave -radix hex $cpu/ID_EX_PC
add wave -radix hex $cpu/ID_EX_alu_ctrl
add wave -radix hex $cpu/ID_EX_bus_a
add wave -radix hex $cpu/alu_input_b
add wave $cpu/z

# Branch and Jump Control
add wave -divider "Branch / Jump Control"
add wave $cpu/ID_EX_Beq
add wave $cpu/ID_EX_Bne
add wave $cpu/ID_EX_J
add wave $cpu/ID_EX_Jr

# Memory Access
add wave -divider "Memory Access"
add wave $cpu/EX_MEM_MemRead
add wave $cpu/EX_MEM_MemWrite
add wave -radix hex $cpu/EX_MEM_alu_result
add wave -radix hex $cpu/EX_MEM_bus_b
add wave -radix hex $cpu/data_out

# Write Back
add wave -divider "Write Back"
add wave $cpu/MEM_WB_regWrite
add wave -radix unsigned $cpu/MEM_WB_rw
add wave -radix hex $cpu/MEM_WB_bus_w

# Waveform formatting
configure wave -namecolwidth 220
configure wave -valuecolwidth 100

# Run simulation
run -all
wave zoom full