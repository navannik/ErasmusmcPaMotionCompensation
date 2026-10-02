function toBaseWorkSpace(vars)
% TOBASEWORKSPACE       copies variables to the workspace
%
%   the function <toWorkSpace> copies variables which are in de cell-array
%   <vars> to the base workspace. The variables are assumed to be in the 
%   calling program
%   NOTE : no check is done if variable exists
%
%     syntax : toWorkSpace(var)
%
%   with <vars> a cell-array of variale names
%
%   see also FROMWORKSPACE

% Modifications
%    11-aug-2015 JM   initial version

%% input/output handling

  narginchk(1,1);
  nargoutchk(0,0);
  
%% do for all variables

  nrVars = size(vars,2);
  for ivar = 1:nrVars;
    command = ['assignin(''base'',''' vars{ivar} ''',' vars{ivar} ')'];
    evalin('caller',command);
  end
  
end
% 

