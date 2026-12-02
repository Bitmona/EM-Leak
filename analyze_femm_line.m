function results = analyze_femm_line(filepath, r_vec, y_heights)
% ANALYZE_FEMM_LINE Solves a FEMM .fee or .fem file and extracts E or B along height(s) y.
%   filepath  : Full path to the .fee or .fem file
%   r_vec     : 1D vector of radial sampling positions [mm]
%   y_heights : Scalar or vector of heights y [mm] to sample
%   results   : Struct array with fields (y, r, Fr, Fy, Fmag, type)

[~, ~, ext] = fileparts(filepath);
opendocument(filepath);

if strcmpi(ext, '.fee')
    ei_analyze(1);
    ei_loadsolution();
    mode = 'E';
elseif strcmpi(ext, '.fem')
    mi_analyze(1);
    mi_loadsolution();
    mode = 'B';
else
    error('Unsupported file extension: %s. Expected .fee or .fem.', ext);
end

numH = length(y_heights);
results = struct('y', cell(1, numH), 'r', [], 'Fr', [], 'Fy', [], 'Fmag', [], 'type', mode);

for hIdx = 1:numH
    y_val = y_heights(hIdx);
    Fr = zeros(size(r_vec));
    Fy = zeros(size(r_vec));

    for k = 1:length(r_vec)
        if mode == 'E'
            vals = eo_getpointvalues(r_vec(k), y_val);
            Fr(k) = vals(4); % Er [V/m]
            Fy(k) = vals(5); % Ez [V/m]
        else
            vals = mo_getpointvalues(r_vec(k), y_val);
            Fr(k) = vals(2); % Br [T]
            Fy(k) = vals(3); % Bz [T]
        end
    end

    results(hIdx).y    = y_val;
    results(hIdx).r    = r_vec;
    results(hIdx).Fr   = Fr;
    results(hIdx).Fy   = Fy;
    results(hIdx).Fmag = hypot(Fr, Fy);
    results(hIdx).type = mode;
end

% Clean up FEMM windows
if mode == 'E'
    eo_close();
    ei_close();
else
    mo_close();
    mi_close();
end
end