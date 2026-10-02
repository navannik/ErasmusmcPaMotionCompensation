function [row,col] = ChangeOrder(row,col,nrElem)
%% ChangeOrder
%
%   to be compatible with old software, this routine shifts the order of
%   the indices. In hte new software the row is incremented first, and then
%   the colom. In the old software teh column should be incremented first
%   this routine switches this

  nrRows = find(diff(col)==1);
  nrRows = nrRows(1);
  nrCols = nrElem/nrRows;
  
  rowMatrix = reshape(row,nrRows,nrCols)';
  colMatrix = reshape(col,nrRows,nrCols)';
  
  row = rowMatrix(:);
  col = colMatrix(:);
  
end