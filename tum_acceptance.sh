#!/bin/bash
# One-click acceptance on macOS and Linux. Uses MATLAB if it is on the PATH, else GNU Octave.
cd "$(dirname "$0")" || exit 1
if command -v matlab >/dev/null; then matlab -batch "r=tum_acceptance;exit(~strcmp(r.verdict,'ACCEPTED'))"
else echo "MATLAB not found on the PATH, using GNU Octave: Simulink and toolbox checks will be NOT RUN"; octave --no-gui -q --eval "warning('off','all'); tum_acceptance;"; fi
