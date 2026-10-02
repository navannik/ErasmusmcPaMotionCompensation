function fromBaseWorkSpace(vars)
% FROMBASEWORKSPACE       returns variables from the base workspace 
%
%   the function, <fromBaseWorkSpace> returns variables which names are
%   in the cell-array (vars) to the caller workspace
%
%       syntax : fromBaseWorkSpace(vars)
%
%   with <vars> a cell-array of variable names

%  Modifications
%   11-aug-2015  JM   initial version

%% input output handing

  narginchk(1,1);
  nargoutchk(0,0);
  
%% and for every variable name in <vars>
  
  nrVars = size(vars,2);
  for ivar = 1:nrVars;
    result = evalin('base',vars{ivar});
    assignin('caller',vars{ivar},result);
  end

%% done

end