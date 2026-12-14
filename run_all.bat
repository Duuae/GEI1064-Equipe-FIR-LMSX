@echo off
set V=C:\Xilinx\Vivado\2022.2\bin
if not exist C:\vlsi_work mkdir C:\vlsi_work
cd /d C:\vlsi_work
echo START > status.txt
for %%T in (fir_a0 lms_a1 lms_a2 lms_a3) do (
  echo SIM %%T >> status.txt
  call %V%\xvhdl.bat fx_pkg.vhd %%T.vhd tb_%%T.vhd > log_sim_%%T.txt 2>&1
  call %V%\xelab.bat tb_%%T -s s_%%T -debug off >> log_sim_%%T.txt 2>&1
  call %V%\xsim.bat s_%%T -runall >> log_sim_%%T.txt 2>&1
  echo SYN %%T >> status.txt
  call %V%\vivado.bat -mode batch -source synth_one.tcl -tclargs %%T 10.0 > log_syn_%%T.txt 2>&1
)
echo FIN >> status.txt
