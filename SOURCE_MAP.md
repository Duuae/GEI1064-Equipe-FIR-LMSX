# SOURCE_MAP — origine des résultats cross-flow

| Ligne de cross_flow_comparison.csv | Source | Rapport brut | Origine |
|---|---|---|---|
| XF_A1_VHDL, XF_A3_VHDL | VHDL du projet (03_TIMING_RESOURCES) | A1/A3_timing_summary.rpt, A*_utilization.rpt | reproduit (fbg676-3, 10 ns) |
| XF_LABA_S0, S1, S3 | Lab A3 (hls/fir_lms.cpp, mêmes directives), Vitis HLS 2022.2 | reports_reproduced/S*/fir_lms_csynth.rpt | reproduit (fbg676-3, 10 ns, incertitude 2,7 ns) |
| XF_LABB_B3 | Lab B3 RTL (VHDL structurel), Vivado 2022.2 | reports_reproduced/B3/ | reproduit (hors contexte, 10 ns, 1 thread) |
| HIST_LABA_S1, S3 | Rapport Lab A3 (fbg484-2) | rapport du Lab A3 | original |
| HIST_LABB_B3 | B3/B3/REPORTS (fbg484-2) | timing_summary.rpt | original |

Sources et scripts de reproduction : `A/`, `B/`, `run_xf_a.tcl`, `run_xf_b.tcl`.
Débit = 1 / (Tclk estimé ou chemin critique × II). Pour HLS, Tclk estimé sans l'incertitude de 2,7 ns.
Aucune ligne n'est de comparabilité A : format, niveau de synthèse et algorithme diffèrent.
