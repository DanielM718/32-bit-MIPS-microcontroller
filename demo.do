# Close existing simulation
catch {quit -sim}

# Create work library
if {![file isdirectory work]} {
    vlib work
}

# Compile RTL modules
foreach source [lsort [glob rtl/*.v]] {
    vlog -sv -work work $source
}

# Compile supplied CPU testbench
vlog -sv -work work tb/test_CPU.v

# Load simulation
vsim -voptargs=+acc work.test_CPU

# CPU Inputs
add wave -divider "CPU Inputs"
add wave -label clk sim:/test_CPU/clk
add wave -label rst_n sim:/test_CPU/rst_n

# CPU Outputs
add wave -divider "CPU Outputs"
add wave -radix hex -label PC sim:/test_CPU/PC
add wave -radix hex -label alu_result sim:/test_CPU/alu_result

# Waveform formatting
configure wave -namecolwidth 120
configure wave -valuecolwidth 100
configure wave -timelineunits ns

# Run simulation
run -all
wave zoom full