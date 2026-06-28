addpath(genpath('G:\murab_ugb\libs'));

% Simple tcp server example
port = 55555;
localhost = '127.0.0.1';

% protocol messages
mssgPrepare     = 1;
mssgReady       = 2;
mssgStart       = 3;

% create a listning object with no time out
tcpObj = jtcp('accept', port, 'timeout', 5000,...
    'serialize', false);

jtcp('write', tcpObj, int8(mssgPrepare));

mssg = jtcp('read', tcpObj);
disp('Ready');

jtcp('write', tcpObj, int8(mssgStart));

jtcp('close', tcpObj);
tcpObj = [];
    
