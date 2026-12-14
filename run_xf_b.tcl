set_param general.maxThreads 1
set part xc7k160tfbg676-3
set out rep_B3
file mkdir $out
foreach f [lsort [glob RTL/*.vhd]] { read_vhdl $f }
synth_design -top fir_lms_rtl -part $part -mode out_of_context
create_clock -name clk -period 10.0 [get_ports clk]
set ins [get_ports -filter {DIRECTION == IN && NAME != clk}]
set_input_delay 0 -clock clk $ins
set_output_delay 0 -clock clk [all_outputs]
opt_design
place_design
route_design
report_utilization -file $out/utilization_impl.rpt
report_timing_summary -file $out/timing_impl.rpt
report_timing -max_paths 3 -nworst 1 -path_type full -file $out/critical_paths_impl.rpt
set p [lindex [get_timing_paths -max_paths 1 -setup] 0]
set f [open $out/resume.txt w]
puts $f "part=$part"
puts $f "WNS_ns=[get_property SLACK $p]"
puts $f "delai_donnees_ns=[get_property DATAPATH_DELAY $p]"
puts $f "niveaux_logique=[get_property LOGIC_LEVELS $p]"
puts $f "depart=[get_property STARTPOINT_PIN $p]"
puts $f "arrivee=[get_property ENDPOINT_PIN $p]"
close $f
