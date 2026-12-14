catch {quit -sim}

# Create work library only if missing
if {![file isdirectory work]} {
    vlib work
}

# Recursively find Verilog files
proc find_verilog {dir} {
    set files [glob -nocomplain -directory $dir *.v *.sv]

    foreach subdir [glob -nocomplain -directory $dir -types d *] {
        set files [concat $files [find_verilog $subdir]]
    }

    return [lsort $files]
}

# Compile all Verilog files
foreach dir {rtl tb} {
    foreach source [find_verilog $dir] {
        if {[catch {vlog -sv -work work $source} msg]} {
            puts "COMPILE FAILED: $source"
            puts $msg

            if {[file tail $source] in {decoder.v tb_decoder.v}} {
                error "Decoder compilation failed."
            }
        }
    }
}

# Load decoder simulation
vsim -voptargs=+acc work.test_decoder

# Add signals and run
add wave -r sim:/test_decoder/*
radix hex
run -all
wave zoom full