function draw_traces(x_centers, w, t, y_base, mode, propNames, meshSize)
% DRAW_TRACES Draws rectangular trace cross-sections in an open FEMM document.
%   x_centers : 1D vector of trace center positions [mm] (r for axi, x for planar)
%   w, t      : Trace width and thickness [mm]
%   y_base    : Bottom y-coordinate of the traces [mm]
%   mode      : 'E' (Electrostatics) or 'B' (Magnetics)
%   propNames : Cell array of conductor/circuit names (same length as x_centers)
%   meshSize  : Local mesh size [mm]

    % Check for overlapping traces
    if length(x_centers) > 1 && min(diff(sort(x_centers))) <= w
        error('Traces overlap: minimum center-to-center spacing must exceed width w.');
    end

    for k = 1:length(x_centers)
        xc      = x_centers(k);
        x_left  = xc - w/2;
        x_right = xc + w/2;
        y_top   = y_base + t;
        y_mid   = y_base + t/2;

        if strcmpi(mode, 'E')
            ei_drawrectangle(x_left, y_base, x_right, y_top);

            ei_addblocklabel(xc, y_mid);
            ei_selectlabel(xc, y_mid);
            ei_setblockprop('<No Mesh>', 1, 0, 0);
            ei_clearselected();

            ei_selectsegment(xc,      y_base);
            ei_selectsegment(xc,      y_top);
            ei_selectsegment(x_left,  y_mid);
            ei_selectsegment(x_right, y_mid);
            ei_setsegmentprop('', meshSize, 0, 0, 0, propNames{k});
            ei_clearselected();

        elseif strcmpi(mode, 'B')
            mi_drawrectangle(x_left, y_base, x_right, y_top);

            mi_addblocklabel(xc, y_mid);
            mi_selectlabel(xc, y_mid);
            mi_setblockprop('Copper', 0, meshSize, propNames{k}, 0, 0, 1);
            mi_clearselected();
        end
    end
end