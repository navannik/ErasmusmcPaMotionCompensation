function matout=clip(matin,varargin)
%  matout= clip(MATRIX,MINI,MAXI)
%  matout= clip(MATRIX,[mini maxi])
% clips all values between mini and maxi
if nargin == 2 && numel(varargin{1}) == 2
  lims = varargin{1};
  mini = lims(1); maxi = lims(2);
elseif nargin == 3
  mini = varargin{1};
  maxi = varargin{2};
else
  fprintf(' matout= clip(MATRIX,MINI,MAXI)\n matout= clip(MATRIX,[mini maxi])\n clips all values between mini and maxi')
end

matout=matin;
matout(matin < mini)=mini;
matout(matin > maxi)=maxi;