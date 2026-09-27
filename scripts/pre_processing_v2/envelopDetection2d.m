
function [Env] = envelopDetection2d(RF)
%ENVELOPDETECTIONIMG Summary of this function goes here
%   Detailed explanation goes here
sz = size(RF);
Env = zeros(sz(1), sz(2));
for i = 1:sz(2)
    Env(:,i) = envelopeDetection(RF(:,i));
end


end

