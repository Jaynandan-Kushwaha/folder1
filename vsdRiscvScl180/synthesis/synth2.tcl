# ------------------------------------------------------------
# Load technology libraries
# ------------------------------------------------------------
read_db "/home/Synopsys/pdk/SCL_PDK_3/SCLPDK_V3.0_KIT/scl180/iopad/cio250/4M1L/liberty/tsl18cio250_min.db"
read_db "/home/Synopsys/pdk/SCL_PDK_3/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/4M1IL/liberty/lib_flow_ff/tsl18fs120_scl_ff.db"

set target_library "
/home/Synopsys/pdk/SCL_PDK_3/SCLPDK_V3.0_KIT/scl180/iopad/cio250/4M1L/liberty/tsl18cio250_min.db
/home/Synopsys/pdk/SCL_PDK_3/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/4M1IL/liberty/lib_flow_ff/tsl18fs120_scl_ff.db
"

set link_library "* $target_library"

# ------------------------------------------------------------
# Paths and top module
# ------------------------------------------------------------
set root_dir "/home/jkushwaha/Downloads/vsdRiscvScl180"
set rtl_dir  "$root_dir/rtl"
set top_module "vsdcaravel"

set out_dir "$root_dir/synthesis/output"
set rpt_dir "$root_dir/synthesis/report"

file mkdir $out_dir
file mkdir $rpt_dir

# ------------------------------------------------------------
# REQUIRED VERILOG MACROS  (🔥 CRITICAL FIX 🔥)
# ------------------------------------------------------------
set_app_var verilog_define {OPENFRAME_IO_PADS USE_POWER_PINS}

# ------------------------------------------------------------
# Create blackbox stubs (RAM)
# ------------------------------------------------------------
set bb_file "$root_dir/synthesis/ram_blackbox_stubs.v"
set fp [open $bb_file w]

puts $fp {(* blackbox *) module RAM128(CLK, EN0, VGND, VPWR, A0, Di0, Do0, WE0);
input CLK, EN0, VGND, VPWR;
input [6:0] A0; input [31:0] Di0; input [3:0] WE0;
output [31:0] Do0;
endmodule}

puts $fp {(* blackbox *) module RAM256(VPWR, VGND, CLK, WE0, EN0, A0, Di0, Do0);
inout VPWR, VGND;
input CLK, EN0;
input [7:0] A0; input [31:0] Di0; input [3:0] WE0;
output [31:0] Do0;
endmodule}

close $fp

# ------------------------------------------------------------
# Read RTL
# ------------------------------------------------------------
read_file $rtl_dir/defines.v -format verilog
read_file $bb_file -format verilog

set rtl_files [glob -nocomplain $rtl_dir/*.v]

# ------------------------------------------------------------
# Remove RAM RTL files SAFELY (NO lremove)
# ------------------------------------------------------------
set filtered_files {}
foreach f $rtl_files {
    if {![regexp {(RAM128\.v|RAM256\.v)} $f]} {
        lappend filtered_files $f
    }
}

read_file $filtered_files -format verilog

# ------------------------------------------------------------
# Elaborate & Link
# ------------------------------------------------------------
elaborate $top_module
link
uniquify

# ------------------------------------------------------------
# Mark RAMs as blackboxes
# ------------------------------------------------------------
foreach blk {RAM128 RAM256} {
    if {[sizeof_collection [get_designs -quiet $blk]] > 0} {
        set_attribute [get_designs $blk] is_black_box true
        set_dont_touch [get_designs $blk]
    }
}

# ------------------------------------------------------------
# Compile (DC-SAFE)
# ------------------------------------------------------------
compile_ultra
compile -incremental

# ------------------------------------------------------------
# Write outputs
# ------------------------------------------------------------
write -format verilog -hierarchy -output "$out_dir/vsdcaravel_synthesis.v"
write -format ddc     -hierarchy -output "$out_dir/vsdcaravel_synthesis.ddc"
write_sdc "$out_dir/vsdcaravel_synthesis.sdc"

# ------------------------------------------------------------
# Reports
# ------------------------------------------------------------
report_area        > "$rpt_dir/area.rpt"
report_power       > "$rpt_dir/power.rpt"
report_timing      > "$rpt_dir/timing.rpt"
report_qor         > "$rpt_dir/qor.rpt"
report_constraint  -all_violators > "$rpt_dir/constraints.rpt"

# ------------------------------------------------------------
# End
# ------------------------------------------------------------

