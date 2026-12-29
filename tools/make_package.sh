#!/bin/bash
# Results of real MATLAB runs (acceptance/*MATLAB*) and the .slx are included if they are here.
# Compact package of this folder: code, documents, sample, block C, models, results, video parts.
# Usage: tools/make_package.sh OUT.zip
cd "$(dirname "$0")/.." || exit 1
n=$(basename "$PWD"); out=$(realpath -m "$1"); rm -f "$out"; cd .. || exit 1
zip -q -9 -r "$out" "$n" -x "$n/cache/*" "$n/acceptance/*Octave*" "$n/acceptance/precheck*" "$n/acceptance/V2_before*" "$n/data/raw/*" "$n/data/processed/*" "$n/video/demo_candidate.mp4" "$n/simulink/*.slxc" "$n/simulink/*.autosave" "$n/video/demo_with_recording.mp4" "*/__pycache__/*" "*/octave-workspace"
zip -q -9 "$out" "$n/data/processed/us101_C.mat"
unzip -tq "$out"
