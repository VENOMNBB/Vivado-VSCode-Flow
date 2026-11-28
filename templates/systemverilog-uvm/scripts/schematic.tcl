# args: $1 = top module, $2... = RTL source files
set top_module [lindex $argv 0]
set rtl_files  [lrange $argv 1 end]

# Set target part (required by synth_design even for -rtl elaboration)
# Override by setting environment variable VIVADO_PART before running make
if {[info exists ::env(VIVADO_PART)]} {
    set part $::env(VIVADO_PART)
} else {
    set part "xc7a100tcsg324-1"
}

read_verilog -sv $rtl_files
synth_design -rtl -name rtl_1 -top $top_module -part $part -flatten_hierarchy none
show_schematic [get_cells -hier]