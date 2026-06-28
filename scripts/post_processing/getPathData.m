function [pathData] = getPathData()
%UNTITLED3 Summary of this function goes here
%   Detailed explanation goes here
tmp = importdata('datapath.txt');
pathData = tmp{1};
end