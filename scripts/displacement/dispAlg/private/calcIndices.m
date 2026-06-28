function [nrElem,axPnts,latPnts,elePnts,indices] = calcIndices(indices,datasize,kernel,mode)
% CALCINDICES
%
%   this routine calculates the axial, lateral and elevational indices (3D) that 
%   determines the kernel and template used for cross-correlation
%
%     syntax [nrElem,row,col,indices] = calcIndices(indices,datasize,kernel,mode)
%
%   with
%     indices    : list of indices in matrix
%     datasize   : size of the data
%     kernel     : size of the kernel used
%     mode       : 1 = don't allow points outside 
%
%     nrElem     : number of elements
%     axPnts     : samplenr of axial points
%     latPnts    : samplenr of lateral points
%     elePnts    : sampelnr of elevational points

% Modifications
%   15-jun-2015  JM    initial version
%   11-aug-2015  JM    indices can be returned (and changed)
%   20-agu-2015  JM    bug in removing indices if outside kernel

%% argument handling

  narginchk(4,4);
  nargoutchk(3,5);
  
%% 2D or 3D ?

  switch length(datasize)
    case 2
      [axPnts,latPnts,indices] = calcIndices2D(indices,datasize,kernel,mode);
      elePnts = [];
    case 3
      [axPnts,latPnts,elePnts,indices] = calcIndices3D(indices,datasize,kernel,mode);
    otherwise
      error('StrainMusic:calcindices','dimension unknown');
  end
  
  nrElem = length(indices);
  
end


%% calcIndices2D 
%
%   2D version of calculation of indices

function [axPnts,latPnts,indices] = calcIndices2D(indices,datasize,kernel,mode)

  % get the axial and lateral indices of the data points

  [axPnts,latPnts] = ind2sub(datasize,indices);
  
  % remove the points thate are inside kernel distance of border if required  
  
  
  if mode == 1
    
    i = find(axPnts <= kernel(1) | axPnts >= (datasize(1) - kernel(1)));
    j = find(latPnts <= kernel(2) | latPnts >= (datasize(2) - kernel(2)));
  
    if ~isempty(i) || ~isempty(j)
      
      disp('==> indices with kernel/template out of dataframe are removed');
%%JM      warning('StrainMusic:calcIndices','kernel/templates that are outside dataframe are removed')
    
      axPnts([i j]) = [];
      latPnts([i j]) = [];
    
      indices = sub2ind(datasize,axPnts,latPnts);
      
    end
  end



end


%% calcIndices3D variant
%
%   #D version of calculation of indices

function [axPnts,latPnts,elePnts,indices] = calcIndices3D(indices,datasize,kernel,mode)

  % get the axial, lateral and elevational indices of the data points

  [axPnts,latPnts,elePnts] = ind2sub(datasize,indices);
  
  % remove the points thate are inside kernel distance of border if required  
  
  if mode == 1
    
    i = find(axPnts <= kernel(1) | axPnts >= (datasize(1) - kernel(1)));
    j = find(latPnts <= kernel(2) | latPnts >= (datasize(2) - kernel(2)));
    k = find(elePnts <= kernel(3) | elePnts >= (datasize(3) - kernel(3)));
    
    if ~isempty(i) || ~isempty(j) || ~isempty(k) 
      
     disp('==> indices with kernel/template out of dataframe are removed');
%%JM     warning('StrainMusic:calcIndices','kernel/templates that are outside dataframe are removed')
    
      axPnts([i j k]) = [];
      latPnts([i j k]) = [];
      elePnts([i j k]) = [];
    
      indices = sub2ind(datasize,axPnts,latPnts,elePnts);
      
    end
  end
  
end