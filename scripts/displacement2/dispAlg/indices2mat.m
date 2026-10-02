function mat = indices2mat(data,size,indices)
%% INDICES2MAT        given a vector, and indices of data, a matrix is created            
%
%   given the indices values and the size of the matrix, this routine interpolates
%   (using meshgrid) and returns matrix with equidistant samples
%
%       syntax mat = indices2mat(data,size,indices);

% Modifications
%   xx-may-2015  JM  initial
%   02-nov-2015  JM  adapted for 3 D

  nrDim = length(size);
  
  switch nrDim
    
    case 2
      
      [row,col] = ind2sub(size,indices);
  
      mat = NaN * ones(size);
      for i=1:length(indices), mat(row(i),col(i)) = data(i); end;
  
    case 3
      
      [row,col,slice] = ind2sub(size,indices);
      
      mat = NaN * ones(size);
      for i=1:length(indices), mat(row(i),col(i),slice(i)) = data(i); end;
      
    otherwise
      
      error('StrainMusic:indices2mat','wrong dimension');
      
  end   
end
