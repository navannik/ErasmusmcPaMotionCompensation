% test indication string

imax = 100;
prog = 0;

fprintf('Progress: %3d%%', prog);

for k = 1:imax
    prog = k;
    fprintf('\b\b\b\b%3d%%', prog);   % overwrite last 4 chars
    pause(0.05);
end

fprintf('\n');