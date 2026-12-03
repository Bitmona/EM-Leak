function generate_B_model(filepath, cfg)
% GENERATE_B_MODEL Builds a planar or axisymmetric FEMM .fem model from struct cfg.
%   Optional field: cfg.useGroundPlane (true/false, default = false in 'axi' mode)

    w = cfg.w; t = cfg.t; h = cfg.h;
    n = length(cfg.x_centers);
    useGnd = isfield(cfg, 'useGroundPlane') && cfg.useGroundPlane;

    newdocument(0);
    if strcmpi(cfg.probType, 'axi')
        mi_probdef(cfg.freq_Hz, 'millimeters', 'axi', 1e-8, 0, 30);
    else
        mi_probdef(cfg.freq_Hz, 'millimeters', 'planar', 1e-8, cfg.depth, 30);
    end

    % Materials
    mi_addmaterial('Air',    1, 1, 0, 0, 0,    0, 0, 1, 0, 0, 0);
    mi_addmaterial('Copper', 1, 1, 0, 0, 58.0, 0, 0, 1, 0, 0, 0);

    % Create one circuit property per trace
    propNames = cell(1, n);
    for k = 1:n
        propNames{k} = sprintf('I_trace_%d', k);
        mi_addcircprop(propNames{k}, cfg.I_traces(k), 1);
    end

    if strcmpi(cfg.probType, 'axi')
        % --- AXISYMMETRIC GEOMETRY (r >= 0) ---
        R_max   = max(cfg.x_centers) + w/2;
        R_sub   = R_max + 15.0; % Matches substrate radius in generate_E_model
        R_bound = max([50.0, 4.0 * R_max, R_sub + 15.0]);

        mu0 = 4 * pi * 1e-7;
        mi_addboundprop('Open_Boundary', 0, 0, 0, 0, 0, 0, 1/(mu0*R_bound*1e-3), 0, 2);

        % Outer 180-deg semicircular boundary
        mi_addnode(0, -R_bound); mi_addnode(0, R_bound);
        mi_addsegment(0, -R_bound, 0, R_bound);
        mi_addarc(0, -R_bound, 0, R_bound, 180, 5);

        % Draw circular traces at height h
        draw_traces(cfg.x_centers, w, t, h, 'B', propNames, 0.02);

        % Optional copper ground disk (z = -t to 0) for AC eddy-current shielding
        if useGnd
            mi_drawrectangle(0, -t, R_sub, 0);
            mi_addblocklabel(R_sub/2, -t/2);
            mi_selectlabel(R_sub/2, -t/2);
            mi_setblockprop('Copper', 0, 0.025, '<None>', 0, 0, 0);
            mi_clearselected();
        end

        % Air label (placed well above traces and ground disk)
        mi_addblocklabel(R_bound/2, R_bound/2);
        mi_selectlabel(R_bound/2, R_bound/2);
        mi_setblockprop('Air', 0, 1.0, '<None>', 0, 0, 0);
        mi_clearselected();

        % Open boundary on outer arc
        mi_selectarcsegment(R_bound, 0);
        mi_setarcsegmentprop(5, 'Open_Boundary', 0, 0);
        mi_clearselected();

    else
        % --- PLANAR GEOMETRY (symmetric about x = 0) ---
        X_max = max(abs(cfg.x_centers)) + w/2;
        W_sub = max(20.0, 2*X_max + 16.0);
        W_box = W_sub + 16.0;
        H_box = max(15.0, W_sub * 0.75);

        mi_addboundprop('A_zero', 0, 0, 0, 0, 0, 0, 0, 0, 0);
        mi_addcircprop('I_gnd', -sum(cfg.I_traces), 1);

        mi_drawrectangle(-W_box/2, -H_box/2, W_box/2, H_box);
        mi_drawrectangle(-W_sub/2, -t,       W_sub/2, 0); % Ground plane

        draw_traces(cfg.x_centers, w, t, h, 'B', propNames, 0.02);

        % Labels
        mi_addblocklabel(0, H_box - 2.0);
        mi_selectlabel(0, H_box - 2.0);
        mi_setblockprop('Air', 0, 0.5, '<None>', 0, 0, 0);
        mi_clearselected();

        mi_addblocklabel(0, -t/2);
        mi_selectlabel(0, -t/2);
        mi_setblockprop('Copper', 0, 0.05, 'I_gnd', 0, 0, 1);
        mi_clearselected();

        % Outer Box Boundary
        mi_selectsegment(0, H_box);     mi_selectsegment(0, -H_box/2);
        mi_selectsegment(-W_box/2, 0);  mi_selectsegment(W_box/2, 0);
        mi_setsegmentprop('A_zero', 0.5, 0, 0, 0);
        mi_clearselected();
    end

    mi_saveas(filepath);
    mi_close();
end
