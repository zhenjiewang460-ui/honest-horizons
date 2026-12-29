function setMatlabFunctionCode(b,txt)
%SETMATLABFUNCTIONCODE  Replace the code of a MATLAB Function block.
try                                                  % R2021b and later
    c = get_param(b,'MATLABFunctionConfiguration');
    c.FunctionScript = txt;
catch                                                % older releases
    r = sfroot;
    e = r.find('-isa','Stateflow.EMChart','Path',b);
    e.Script = txt;
end
end
