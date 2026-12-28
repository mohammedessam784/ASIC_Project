%% hamming_ref.m — Golden Reference & Vector Generator (encode-only)
clear; clc;

script_dir = fileparts(mfilename('fullpath'));
if isempty(script_dir), script_dir = pwd; end
vec_dir = fullfile(script_dir, '..', 'tb', 'vectors');
if ~exist(vec_dir, 'dir'), mkdir(vec_dir); end

%% 1. TX Encoding with encode() (all 2048 payloads: 0x000..0x7FF)
% Verified mapping: encode(msg_msb, 15, 11, 'hamming') = [P(3:0), D(10:0)]
% Swap halves to match RTL format {DATA[10:0], P[3:0]}
all_vals  = uint16((0:2047)');
msg_msb   = dec2bin(all_vals, 11) - '0';
cw_ml     = encode(msg_msb, 15, 11, 'hamming');   % [P(3:0), D(10:0)]
cw_rtl    = [cw_ml(:, 5:15), cw_ml(:, 1:4)];     % [D(10:0), P(3:0)]
tx_golden = uint16(cw_rtl * (2.^(14:-1:0))');

%% 2. RX Syndrome Checks via encode() (Clean + All 1-Bit & 2-Bit Errors)
assert(~any(any(rx_syndrome(tx_golden), 2)), 'Clean codeword gave S ~= 0!');

masks_1b  = bitshift(uint16(1), 0:14)';
pairs_2b  = nchoosek(0:14, 2);
masks_2b  = bitor(bitshift(uint16(1), pairs_2b(:, 1)), ...
    bitshift(uint16(1), pairs_2b(:, 2)));
err_masks = [masks_1b; masks_2b];

hdr_cw = uint16(hex2dec('7EBE'));
for base_cw = [hdr_cw, tx_golden(hex2dec('5A3') + 1)]
    S = rx_syndrome(bitxor(base_cw, err_masks));
    assert(all(any(S, 2)), 'Missed a 1-bit or 2-bit error!');
end

%% 3. Simulate & Print Directed Cases (Error-Free + Errors) for Part I Report
fprintf('Case                      | TX CW  | Mask   | RX CW  | S[3:0] | Err\n');
fprintf('--------------------------|--------|--------|--------|--------|----\n');
demo_cases = { ...
    'Clean Header (0x7EB)',     '7EBE', '0000'; ...
    'Clean Payload (0x5A3)',    '5A35', '0000'; ...
    'Clean Zero (0x000)',       '0000', '0000'; ...
    'Clean Max (0x7FF)',        '7FFF', '0000'; ...
    '1-bit HDR Parity (P1)',    '7EBE', '0002'; ...
    '1-bit HDR Data (D4)',      '7EBE', '0100'; ...
    '1-bit PLD Data (D5)',      '5A35', '0200'; ...
    '1-bit PLD Parity (P0)',    '5A35', '0001'; ...
    '2-bit HDR (P1,P0)',        '7EBE', '0003'; ...
    '2-bit PLD (D10,D4)',       '5A35', '4100'; ...
    '3-bit Alias (0x1003)*',    '7EBE', '1003'  ...
    };
for i = 1:size(demo_cases, 1)
    tx_w = uint16(hex2dec(demo_cases{i, 2}));
    msk  = uint16(hex2dec(demo_cases{i, 3}));
    rx_w = bitxor(tx_w, msk);
    S    = rx_syndrome(rx_w);
    fprintf('%-25s | 0x%04X | 0x%04X | 0x%04X |  %s  |  %d\n', ...
        demo_cases{i, 1}, tx_w, msk, rx_w, sprintf('%d', S), any(S));
end

fprintf('Sweep summary: 2048/2048 clean PASS | 15/15 1-bit detected | 105/105 2-bit detected\n');

%% 4. Export Hex Vector Files for SystemVerilog Testbench
fid = fopen(fullfile(vec_dir, 'tx_golden.hex'), 'w');
fprintf(fid, '%04X\n', tx_golden);
fclose(fid);

fid = fopen(fullfile(vec_dir, 'err_masks_1b_2b.hex'), 'w');
fprintf(fid, '%04X\n', err_masks);
fclose(fid);

% Fields: payload hdr_err pld_err exp_hdr_err exp_pld_err exp_rx_data
scenarios = [ ...
    hex2dec('5A3'), hex2dec('0000'), hex2dec('0000'); ...
    hex2dec('000'), hex2dec('0000'), hex2dec('0000'); ...
    hex2dec('7FF'), hex2dec('0000'), hex2dec('0000'); ...
    hex2dec('5A3'), hex2dec('0002'), hex2dec('0000'); ...
    hex2dec('5A3'), hex2dec('0100'), hex2dec('0000'); ...
    hex2dec('5A3'), hex2dec('0000'), hex2dec('0200'); ...
    hex2dec('5A3'), hex2dec('0000'), hex2dec('0001'); ...
    hex2dec('5A3'), hex2dec('0003'), hex2dec('0000'); ...
    hex2dec('5A3'), hex2dec('0000'), hex2dec('4100'); ...
    hex2dec('7EB'), hex2dec('0000'), hex2dec('0000'); ...
    hex2dec('31C'), hex2dec('0000'), hex2dec('0000'); ...
    hex2dec('7EB'), hex2dec('0002'), hex2dec('0000'); ...
    hex2dec('2B5'), hex2dec('0000'), hex2dec('0000')  ...
    ];

fid = fopen(fullfile(vec_dir, 'top_scenarios.hex'), 'w');
for k = 1:size(scenarios, 1)
    d  = uint16(scenarios(k, 1));
    hm = uint16(scenarios(k, 2));
    pm = uint16(scenarios(k, 3));
    
    he = any(rx_syndrome(bitxor(hdr_cw, hm)));
    pe = (~he) && any(rx_syndrome(bitxor(tx_golden(double(d) + 1), pm)));
    ed = d * uint16(~he && ~pe);
    fprintf(fid, '%03X %04X %04X %d %d %03X\n', d, hm, pm, he, pe, ed);
end
fclose(fid);
fprintf('Exported tx_golden.hex, err_masks_1b_2b.hex, top_scenarios.hex -> %s\n', vec_dir);

%% Local Helper: Recompute Parity with encode() & XOR with Received Parity
function S = rx_syndrome(rx_words)
rx_bits = dec2bin(rx_words, 15) - '0';
cw_rec  = encode(rx_bits(:, 1:11), 15, 11, 'hamming'); % [P(3:0), D(10:0)]
S       = xor(cw_rec(:, 1:4), rx_bits(:, 12:15));    % S[3:0] = P_calc ^ P_rx
end