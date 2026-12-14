# Lab A3 - Partie optimisation (int 32 bits)
# Usage (invite de commandes Vitis HLS 2022.2, dans le dossier Lab_A3) :
#     vitis_hls -f tcl/run_a3_int.tcl
# Cree le projet fir_lms_a3 avec toutes les solutions. Meme code, meme FPGA,
# meme horloge, meme config_compile : seules les directives changent.

set TOP fir_lms

proc nouvelle_solution {nom} {
    open_solution -reset $nom -flow_target vivado
    set_part {xc7k160tfbg676-3}
    create_clock -period 10 -name default
    set_clock_uncertainty 2.7
    config_compile -pipeline_loops 0
}

open_project -reset fir_lms_xf
set_top $TOP
add_files hls/fir_lms.cpp
add_files -tb hls/fir_lms_tb_int.cpp -cflags "-fwrapv"

# ---------- S0 : reference (aucune directive) ----------
nouvelle_solution S0
csim_design
csynth_design

# ---------- S1 : optimisation des boucles ----------
# S1 : H3 + H4 (A2) - UNROLL complet + ARRAY_PARTITION complete de w et x
nouvelle_solution S1
set_directive_array_partition -type complete -dim 1 $TOP w
set_directive_array_partition -type complete -dim 1 $TOP x
set_directive_unroll shift_fn/Shift_Loop
set_directive_unroll fir_fn/FIR_Loop
set_directive_unroll lms_fn/LMS_Loop
csynth_design

# ---------- S2 : optimisation des sous-fonctions ----------
# ---------- S3 : fonction complete ----------
# PIPELINE de la fonction (deroule les boucles) + ARRAY_PARTITION + INLINE
nouvelle_solution S3
set_directive_inline shift_fn
set_directive_inline fir_fn
set_directive_inline lms_fn
set_directive_array_partition -type complete -dim 1 $TOP w
set_directive_array_partition -type complete -dim 1 $TOP x
set_directive_pipeline -II 1 $TOP
csynth_design


exit
