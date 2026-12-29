function lim = blockLimits(name)
%BLOCKLIMITS  Usable time range [s from file start] of every block.
%   Upper limits of B and C: entry time of the last vehicle contained in the
%   public mirror, which is truncated at 1,048,576 rows (spreadsheet limit).
%   After that time surrounding vehicles would be missing.
switch name
    case 'A', lim = [0 803];
    case 'B', lim = [0 691];
    case 'C', lim = [0 630];
    case 'Corig', lim = [0 630];     % block C again, from the original file
    case 'C2', lim = [720 929];      % rest of that file: missing in the mirror, never seen
    case 'I1', lim = [0 946];        % original files: last entry time
    case 'I2', lim = [0 908];
    case 'I3', lim = [0 1013];
end
end
