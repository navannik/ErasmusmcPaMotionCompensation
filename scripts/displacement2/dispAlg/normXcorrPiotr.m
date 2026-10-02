function [ccf,maxVal,maxPos] = normXcorrPiotr(template,kernel,additional)
%NORMXCORRPIOTRNEW     normalized cross correlation using Piotr Dollar's toolbox
%
%  this function calculatest the displacements between 2 frames with a 
%  normalixed cross-correlation function. This is a parallel implementation
%
%      syntax : [ccf,maxVal,maxPos] = normXcorrPiotr(kernel,template,additional)
%
%  input parameters
%         - kernel     : 3D or 4D matrix containing all kernels. last
%                      : dimension contains the number of kernels
%         - template   : 3/4D matrix containing all templates, last dimension 
%                      : contains the number of templates
%         - additional : additional parameters (.ncores)
%
%  output parameters
%         - ccf       : crosscorrelaton matrix 3D/4D, last dimension is
%                     : number of template/kernel combination
%         - maxValue  : maximum value
%         - maxPos    : location of the peaks

%   Modifications
%        24-jun-2015    JM   initial version
%        28-jul-2015    JM   changed after input/output modification
%        13-aug-2015    JM   normxcorrn used (Piotr Dollar's toolbox)ndm
%        07-okt-2015    JM   now row vectors
%        14-mar-2016    JM   adapted for planes

%% some parameter checking

  narginchk(3,3);
  nargoutchk(2,3);

  nrDimensions = size(kernel.size,2);
  nrFrames = size(kernel.data,2);

  ccfsize = kernel.size - template.size + 1;
  
%% addtional parameters ok ?

  assert(isfield(additional,'ncores'),'StrainMusic:NormXcorrPiotr','ncores parameter unknown');

%% handle the number of Workers used

  numWorkers = getNumWorkers(additional.ncores);

%% allocation of some data

  ccfdata{nrFrames} = [];

  maxPos.ax = [];
  maxPos.lat = [];
  maxPos.ele = [];
  
  maxVal = NaN * ones(1,nrFrames);
  posMax = NaN * ones(1,nrFrames);
 
  parfor (i=1:nrFrames, numWorkers)
  
    % normalized crosscorelation, use squeeze and reshape for planes
    
    ccfdata{i} = normxcorrn(squeeze(template.data{i}),squeeze(kernel.data{i}),'valid');
    ccfdata{i} = reshape(ccfdata{i},ccfsize);
    
    % and find the maximum
    
    [maxVal(i),tmpPosition] = max(ccfdata{i}(:));
    posMax(i) = tmpPosition(1);
    
  end
  
%% and convert the index of the top to an ax (1), lateral(2) and elevation (3) position 
  
  switch nrDimensions
    case 2
      [maxPos.ax,maxPos.lat] = ind2sub(ccfsize,posMax);
    case 3
      [maxPos.ax,maxPos.lat,maxPos.ele] = ind2sub(ccfsize,posMax);
    otherwise
      error('StrainMusic:normXcorrPiotr','wrong number of dimensions');
  end

%% and cross correlation matrix 

  ccf.size = ccfsize;
  ccf.data = ccfdata;
  
end
