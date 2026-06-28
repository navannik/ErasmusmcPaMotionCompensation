function [data,indices,matsize] = mat2indices(data)
%% matToIndices     ; returns data and indices in vector for a given matrix
%
%   given a matrix, this function creates a vector form the non NaN's in
%   the matrix and returns the indices and original size
%
%       syntax : [indices,data,matsize] = mat2indices(data)
%
%   see also IND2SUB SUB2IND

%   Modifications
%     09-jul-2015  JM    initial version
%     02-nov-2015  JM    data now row-vector

  matsize = size(data);
  data = data(:)';
  indices = 1:numel(data);
  
  indices(isnan(data)) = [];
  data(isnan(data)) = [];
  
end