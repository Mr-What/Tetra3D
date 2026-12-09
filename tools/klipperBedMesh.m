function [txt, Zg] = klipperBedMesh(pts, xg, yg, varargin)
%KLIPPERBEDMESH Resample scattered bed measurements into a Klipper bed_mesh profile.
%
%   TXT = KLIPPERBEDMESH(PTS, XG, YG) takes an N-by-3 matrix PTS of bed
%   measurements [X Y Z], resamples them onto the grid defined by the axis
%   vectors XG (x) and YG (y), and returns the text of a Klipper
%   "[bed_mesh <profile>]" SAVE_CONFIG section, ready to paste at the
%   bottom of printer.cfg.
%
%   [TXT, ZG] = KLIPPERBEDMESH(...) also returns the resampled mesh,
%   ZG(i,j) = Z at (XG(j), YG(i)) -- rows are Y, columns are X, which is
%   the same order Klipper stores the "points" matrix in.
%
%   Interpolation
%     * Grid points inside the Delaunay triangulation of the measured XY
%       locations (inside a triangle of measurements) use triangulation-
%       based cubic interpolation (griddata 'cubic', C1-continuous).
%     * Grid points outside every triangle take the Z of the nearest
%       measurement (nearest-neighbour extrapolation).
%     Rows of PTS containing NaN/Inf are dropped; repeated XY locations
%     are averaged.
%
%   Grid requirements (Klipper rebuilds the grid from min/max/count, so
%   the axes must be evenly spaced):
%     * XG and YG strictly increasing, evenly spaced, >= 3 points each.
%     * Lagrange upsampling allows at most 6 points per axis; bicubic
%       needs at least 4.
%
%   Name-value options
%     'ProfileName'   profile name                        (default 'default')
%     'MeshPPS'       [mesh_x_pps mesh_y_pps]              (default [2 2])
%     'Algo'          'auto' | 'lagrange' | 'bicubic'      (default 'auto':
%                     lagrange if both counts <= 6, else bicubic)
%     'Tension'       bicubic tension                      (default 0.2)
%     'ZeroAt'        [x y]: shift the mesh so Z = 0 there (default [] = none)
%     'IncludeHeader' prepend the "SAVE_CONFIG" banner     (default true)
%                     Set false if printer.cfg already has a SAVE_CONFIG
%                     block (e.g. from DELTA_CALIBRATE) and you are only
%                     appending this section to it.
%     'FileName'      also write the text to this file     (default '')
%     'Plot'          plot measurements and mesh           (default false)
%
%   With no output argument the text is printed to the command window.
%
%   Example
%     % 19 measurements on a triangular bed, resampled on a 7x7 grid
%     pts = [x(:) y(:) z(:)];
%     ax  = linspace(-120, 120, 7);
%     klipperBedMesh(pts, ax, ax, 'ProfileName', 'tetra', 'Plot', true);

    % ---------------- Parse inputs ----------------
    p = inputParser;
    p.FunctionName = 'klipperBedMesh';
    addRequired(p, 'pts', @(v) isnumeric(v) && ismatrix(v) && size(v,2) == 3);
    addRequired(p, 'xg',  @(v) isnumeric(v) && isvector(v));
    addRequired(p, 'yg',  @(v) isnumeric(v) && isvector(v));
    addParameter(p, 'ProfileName',   'default', @(v) ischar(v) || isstring(v));
    addParameter(p, 'MeshPPS',       [2 2],     @(v) isnumeric(v) && any(numel(v) == [1 2]) && all(v >= 0) && all(v == round(v)));
    addParameter(p, 'Algo',          'auto',    @(v) ischar(v) || isstring(v));
    addParameter(p, 'Tension',       0.2,       @(v) isnumeric(v) && isscalar(v) && v >= 0 && v <= 2);
    addParameter(p, 'ZeroAt',        [],        @(v) isempty(v) || (isnumeric(v) && numel(v) == 2));
    addParameter(p, 'IncludeHeader', true,      @(v) islogical(v) || isnumeric(v));
    addParameter(p, 'FileName',      '',        @(v) ischar(v) || isstring(v));
    addParameter(p, 'Plot',          false,     @(v) islogical(v) || isnumeric(v));
    parse(p, pts, xg, yg, varargin{:});
    o = p.Results;

    profileName = char(o.ProfileName);
    if isempty(strtrim(profileName)) || any(isspace(profileName))
        error('klipperBedMesh:badName', 'ProfileName must be non-empty and contain no spaces.');
    end
    pps = double(o.MeshPPS(:).');
    if isscalar(pps), pps = [pps pps]; end

    xg = double(xg(:).');
    yg = double(yg(:).');
    checkAxis(xg, 'XG');
    checkAxis(yg, 'YG');
    nx = numel(xg);
    ny = numel(yg);

    % ---------------- Clean measurements ----------------
    pts = double(pts);
    pts = pts(all(isfinite(pts), 2), :);
    [xy, ~, ic] = unique(pts(:, 1:2), 'rows');
    z  = accumarray(ic, pts(:, 3), [], @mean);
    x  = xy(:, 1);
    y  = xy(:, 2);
    if numel(z) < 3
        error('klipperBedMesh:tooFewPoints', 'Need at least 3 distinct XY measurement locations.');
    end
    if rank([x - mean(x), y - mean(y)], 1e-9 * max(1, max(abs(xy(:))))) < 2
        error('klipperBedMesh:collinear', 'Measurement XY locations are collinear; no triangles can be formed.');
    end

    % ---------------- Resample ----------------
    [XG, YG] = meshgrid(xg, yg);            % rows = Y, cols = X (Klipper order)
    Zg = interpScattered(x, y, z, XG, YG);

    if ~isempty(o.ZeroAt)
        z0 = interpScattered(x, y, z, o.ZeroAt(1), o.ZeroAt(2));
        Zg = Zg - z0;
    end

    % ---------------- Upsampling algorithm ----------------
    algo = lower(char(o.Algo));
    switch algo
        case 'auto'
            if nx <= 6 && ny <= 6
                algo = 'lagrange';
            else
                algo = 'bicubic';
            end
        case 'lagrange'
            if (nx > 6 || ny > 6) && any(pps > 0)
                error('klipperBedMesh:lagrangeCount', ...
                    'Klipper''s lagrange algo allows at most 6 points per axis (got %d x %d). Use ''bicubic''.', nx, ny);
            end
        case 'bicubic'
            if (nx < 4 || ny < 4) && any(pps > 0)
                warning('klipperBedMesh:bicubicCount', ...
                    'Klipper''s bicubic algo needs >= 4 points per axis (got %d x %d); Klipper will fall back to lagrange.', nx, ny);
            end
        otherwise
            error('klipperBedMesh:badAlgo', 'Algo must be ''auto'', ''lagrange'' or ''bicubic''.');
    end

    % ---------------- Build text ----------------
    L = {};
    if o.IncludeHeader
        L{end+1} = '#*# <---------------------- SAVE_CONFIG ---------------------->';
        L{end+1} = '#*# DO NOT EDIT THIS BLOCK OR BELOW. The contents are auto-generated.';
    end
    L{end+1} = '#*#';                         % section separator
    L{end+1} = sprintf('#*# [bed_mesh %s]', profileName);
    L{end+1} = '#*# version = 1';
    L{end+1} = '#*# points =';
    for r = 1:ny
        row = sprintf('%.6f, ', Zg(r, :));
        L{end+1} = ['#*# ' char(9) row(1:end-2)]; %#ok<AGROW>
    end
    L{end+1} = sprintf('#*# x_count = %d', nx);
    L{end+1} = sprintf('#*# y_count = %d', ny);
    L{end+1} = sprintf('#*# mesh_x_pps = %d', pps(1));
    L{end+1} = sprintf('#*# mesh_y_pps = %d', pps(2));
    L{end+1} = sprintf('#*# algo = %s', algo);
    L{end+1} = sprintf('#*# tension = %s', fmtnum(o.Tension));
    L{end+1} = sprintf('#*# min_x = %s', fmtnum(xg(1)));
    L{end+1} = sprintf('#*# max_x = %s', fmtnum(xg(end)));
    L{end+1} = sprintf('#*# min_y = %s', fmtnum(yg(1)));
    L{end+1} = sprintf('#*# max_y = %s', fmtnum(yg(end)));

    txt = [strjoin(L, newline) newline];

    % ---------------- Optional outputs ----------------
    fname = char(o.FileName);
    if ~isempty(fname)
        fid = fopen(fname, 'w');
        if fid < 0
            error('klipperBedMesh:fileOpen', 'Could not open "%s" for writing.', fname);
        end
        cleaner = onCleanup(@() fclose(fid));
        fprintf(fid, '%s', txt);
    end

    if o.Plot
        plotMesh(x, y, z, XG, YG, Zg, o.ZeroAt, profileName);
    end

    if nargout == 0
        fprintf('%s', txt);
        clear txt
    end
end

% =====================================================================
function zq = interpScattered(x, y, z, xq, yq)
% Cubic interpolation inside the triangulation; nearest neighbour outside.
    zq  = griddata(x, y, z, xq, yq, 'cubic');
    out = isnan(zq);
    if any(out(:))
        k = dsearchn([x y], [xq(out) yq(out)]);
        zq(out) = z(k);
    end
end

% =====================================================================
function checkAxis(v, name)
    if numel(v) < 3
        error('klipperBedMesh:axisCount', '%s needs at least 3 points (Klipper minimum).', name);
    end
    if any(~isfinite(v))
        error('klipperBedMesh:axisFinite', '%s must be finite.', name);
    end
    d = diff(v);
    if any(d <= 0)
        error('klipperBedMesh:axisOrder', '%s must be strictly increasing.', name);
    end
    if max(abs(d - mean(d))) > 1e-6 * (v(end) - v(1))
        error('klipperBedMesh:axisSpacing', ...
            ['%s must be evenly spaced: Klipper rebuilds the grid from min, max and count. ' ...
             'Use linspace(min, max, count).'], name);
    end
end

% =====================================================================
function s = fmtnum(v)
% Compact float formatting similar to Python's repr: 10 -> "10.0", 0.2 -> "0.2".
    s = sprintf('%.6f', v);
    s = regexprep(s, '0+$', '');
    s = regexprep(s, '\.$', '.0');
end

% =====================================================================
function plotMesh(x, y, z, XG, YG, Zg, zeroAt, profileName)
    figure('Name', ['bed_mesh ' profileName]);
    surf(XG, YG, Zg, 'FaceAlpha', 0.7, 'EdgeColor', [0.3 0.3 0.3]);
    hold on
    zShift = 0;
    if ~isempty(zeroAt)
        zShift = interpScattered(x, y, z, zeroAt(1), zeroAt(2));
    end
    plot3(x, y, z - zShift, 'ko', 'MarkerFaceColor', 'r', 'MarkerSize', 6);
    tri = delaunay(x, y);
    triplot(tri, x, y, 'Color', [0.5 0.5 0.5]);   % footprint of the cubic region at Z = 0
    hold off
    axis tight; grid on; colorbar
    xlabel('X (mm)'); ylabel('Y (mm)'); zlabel('Z (mm)');
    title(sprintf('bed\\_mesh %s: measurements (red) and resampled grid', profileName));
    legend({'resampled mesh', 'measurements', 'triangulation (cubic region)'}, 'Location', 'best');
    view(-35, 30);
end
