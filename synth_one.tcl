# usage: vivado -mode batch -source synth_one.tcl -tclargs <top> <periode_ns>
set top [lindex $argv 0]
set T   [lindex $argv 1]
set out rep_$top
file mkdir $out
set part xc7k160tfbg676-3
read_vhdl fx_pkg.vhd
read_vhdl $top.vhd
synth_design -top $top -part $part -mode out_of_context
create_clock -name clk -period $T [get_ports clk]
set ins [get_ports -filter {DIRECTION == IN && NAME != clk}]
set_input_delay 0 -clock clk $ins
set_output_delay 0 -clock clk [all_outputs]
report_utilization -file $out/utilization_synth.rpt
report_timing_summary -file $out/timing_synth.rpt
opt_design
place_design
route_design
report_utilization -file $out/utilization_impl.rpt
report_timing_summary -file $out/timing_impl.rpt
report_timing -max_paths 3 -nworst 1 -path_type full -file $out/critical_paths_impl.rpt
set p [lindex [get_timing_paths -max_paths 1 -setup] 0]
set f [open $out/resume.txt w]
puts $f "part=$part"
puts $f "top=$top"
puts $f "periode_ns=$T"
puts $f "WNS_ns=[get_property SLACK $p]"
puts $f "delai_donnees_ns=[get_property DATAPATH_DELAY $p]"
puts $f "niveaux_logique=[get_property LOGIC_LEVELS $p]"
puts $f "depart=[get_property STARTPOINT_PIN $p]"
puts $f "arrivee=[get_property ENDPOINT_PIN $p]"
close $f
