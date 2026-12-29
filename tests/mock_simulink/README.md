# Dry-run stand-ins for the Simulink construction API

**This is not Simulink and produces no .slx file.** The functions in this folder
shadow `new_system`, `add_block`, `add_line`, ... so that `build_hh_model.m` can be
executed in GNU Octave. They record the block diagram as data. `interpretModel.m`
then steps through that recorded graph with the discrete semantics of the thirteen
block types in use. Purpose: find wiring mistakes, unconnected ports, duplicate
names and port-count errors before a licence is available.

Never add this folder to the path in MATLAB. The acceptance test in real Simulink is
`simulink/run_simulink.m`.
