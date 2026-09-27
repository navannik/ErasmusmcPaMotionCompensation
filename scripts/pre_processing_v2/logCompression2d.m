function [Signal] = logCompression2d(Env, a, normalise)
%UNTITLED3 Summary of this function goes here
%   Detailed explanation goes here
sz = size(Env);
Signal = zeros(sz(1), sz(2));
for i = 1:sz(2)
    Signal(:,i) = logCompression(Env(:,i), a, normalise);
end

end