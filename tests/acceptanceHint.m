function h = acceptanceHint(msg)
%ACCEPTANCEHINT  First thing to try for an error message of the acceptance run.
H = {'is missing|unpack','A file of the package is missing. Unpack the ZIP again, completely, into an empty folder.'
'allFinite|edge case|unit test','A test of the code failed. Compare the lines printed above it with results/logs/v2_acceptance_octave.txt; a changed file in src or simulink is the usual cause.'
'compiler|mex','No C compiler. MATLAB Online needs none. Windows: Add-Ons, "MATLAB Support for MinGW-w64 C/C++/Fortran Compiler"; macOS: xcode-select --install. Then: mex -setup C'
'[Ll]icen[sc]e','No licence for this product. Check with: license(''test'',''Simulink''). Sign in again with the TUM account or add the product in the installer.'
'there is no block|no block named|find_system|Invalid Simulink object|not find block','A library path differs in this release. Open the Library Browser, find the block, correct the path in simulink/build_hh_model.m.'
'does not have a parameter|parameter named','A block parameter is named differently in this release. Compare with: get_param(block,''DialogParameters'') and correct simulink/build_hh_model.m.'
'[Dd]imension|[Ss]ize|width','Signal sizes. Open simulink/hh_closed_loop.slx, Debug > Information Overlays > Signal Dimensions, compare with the Signal Specification block behind each state.'
'algebraic loop','A state delay is missing in the loop that Simulink names. Each state must pass its Unit Delay (function state in build_hh_model.m).'
'values logged','Log length. StopTime must be (n-1)*0.1 s and every To Workspace block must run at 0.1 s.'
'Undefined function|not found|Unrecognized function','A function is missing. Start in the project folder; toolbox functions need the product named in the acceptance table.'
'convention','The toolbox computes something else than expected. Report both printed differences; do not change the weights.'
'stored reference|published table','Numbers differ from Octave. Note the size: below 1e-3 is rounding in long loops, above that is a real difference. Send log.txt.'
'[Pp]ermission|writ','The folder is read only. Unpack the ZIP into a folder of your own, not into Program Files or inside the ZIP viewer.'};
h = 'Unknown message. Keep log.txt and open the file and line that it names.';
for i = 1:size(H,1), if ~isempty(regexp(msg,H{i,1},'once')), h = H{i,2}; return, end, end
end
