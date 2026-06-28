function n = getNumWorkers(wantToUse)
% GETNUMWORKERS     returns the number of available workers
%
%   thsi function returns a number of parallel workers. This unumber is
%   the wanted number to use if their are more workers available, else
%   the number of workers available. Alwasy one core is left over
%
%     synatax : numWorks = getNumWorkers(wantTosUse)
%
%   see also GCP

% Modifications
%   27-aug-2015  JM  initial version

%% argument checking

  narginchk(0,1)
  nargoutchk(0,1);
  if (nargin == 0), wantToUse = []; end;
  
  n = 1;
%% and get the number of workers available

  parObject = gcp;
  if (parObject.Connected)
%%JM    n = parObject.NumWorkers-1;
    n = parObject.NumWorkers;
    if (n<1), n=1; end;
  end

%% and compare it with the number wanted to use

  if ~isempty(wantToUse)
    if n > wantToUse, n = wantToUse; end;
  end
  
end
