#!/bin/bash
# Reproduce training and development experiments with 4 Octave processes.
# (In MATLAB simply use run_all.m; this script only shortens waiting time.)
cd "$(dirname "$0")/.." || exit 1
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
mkdir -p cache/log
o(){ octave --no-gui -q --eval "warning('off','all'); startup_hh; $1" 2>&1; }
o "cfg=hhConfig(); loadWindows('A',cfg); leakyWindows('A',11,cfg); leakyWindows('B',11,cfg);" &
o "cfg=hhConfig(); loadWindows('B',cfg); leakyWindows('A',21,cfg); leakyWindows('B',21,cfg);" &
o "cfg=hhConfig(); noisyWindows('A',0.3,cfg); leakyWindows('A',41,cfg); leakyWindows('B',41,cfg);" &
wait
( o "exp1_benchmark(1:3:31)"; o "exp2_leakage(1:4:27)" ) > cache/log/w1.txt &
( o "exp1_benchmark(2:3:31)"; o "exp2_leakage(2:4:27)" ) > cache/log/w2.txt &
( o "exp1_benchmark(3:3:31)"; o "exp2_leakage(3:4:27)" ) > cache/log/w3.txt &
( o "final_train(1:6)"; o "exp4_train({'plain','robust'})"; o "exp2_leakage(4:4:27)" ) > cache/log/w4.txt &
wait
o "summarizeDev;"
echo "training done"
