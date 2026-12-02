function generate_E_model(filepath, cfg)
% GENERATE_E_MODEL Builds a planar or axisymmetric FEMM .fee model from struct cfg.

    w = cfg.w; t = cfg.t; h = cfg.h;
    n = length(cfg.x_centers);

    newdocument(1);
    if strcmpi(cfg.probType, 'axi')
        ei_probdef('millimeters', 'axi', 1e-8, 0, 30);
    else
        ei_probdef('millimeters', 'planar', 1e-8, cfg.depth, 30);
    end

    % Materials & Ground
    ei_addmaterial('Air', 1.0, 1.0, 0);
    ei_addmaterial('FR4', 4.4, 4.4, 0);
    ei_addconductorprop('Ground', 0.0, 0, 1);

    % Create one conductor property per trace
    propNames = cell(1, n);
    for k = 1:n
        propNames{k} = sprintf('Trace_%d', k);
        ei_addconductorprop(propNames{k}, cfg.V_traces(k), 0, 1);
    end

    if strcmpi(cfg.probType, 'axi')
        % --- AXISYMMETRIC GEOMETRY (r >= 0) ---
        R_max   = max(cfg.x_centers) + w/2;
        R_sub   = R_max + 15.0;
        R_bound = max(50.0, 4.0 * R_max);

        eps0 = 8.8541878e-12;
        ei_addboundprop('Open_Boundary', 0, 0, eps0 / (R_bound * 1e-3), 0, 1);

        ei_drawrectangle(0, 0, R_sub, h);
        ei_addnode(R_bound, 0); ei_addnode(0, R_bound);
        ei_addsegment(R_sub, 0, R_bound, 0);
        ei_addsegment(0, h, 0, R_bound);
        ei_addarc(R_bound, 0, 0, R_bound, 90, 5);

        draw_traces(cfg.x_centers, w, t, h, 'E', propNames, 0.05);

        % Labels
        ei_addblocklabel(R_sub/2, h/2);
        ei_selectlabel(R_sub/2, h/2); ei_setblockprop('FR4', 0, 0.2, 0); ei_clearselected();

        ei_addblocklabel(R_bound/2, R_bound/2);
        ei_selectlabel(R_bound/2, R_bound/2); ei_setblockprop('Air', 0, 1.0, 0); ei_clearselected();

        % Boundaries
        ei_selectsegment(R_sub/2, 0); ei_selectsegment((R_sub + R_bound)/2, 0);
        ei_setsegmentprop('', 0.2, 0, 0, 0, 'Ground'); ei_clearselected();

        ei_selectarcsegment(R_bound*cosd(45), R_bound*sind(45));
        ei_setarcsegmentprop(5, 'Open_Boundary', 0, 0, '<None>'); ei_clearselected();

    else
        % --- PLANAR GEOMETRY (symmetric about x = 0) ---
        X_max = max(abs(cfg.x_centers)) + w/2;
        W_sub = max(20.0, 2*X_max + 16.0);
        W_box = W_sub + 16.0;
        H_box = max(15.0, W_sub * 0.75);

        ei_addboundprop('V_zero', 0, 0, 0, 0, 0);

        ei_drawrectangle(-W_box/2, 0, W_box/2, H_box);
        ei_drawrectangle(-W_sub/2, 0, W_sub/2, h);

        draw_traces(cfg.x_centers, w, t, h, 'E', propNames, 0.05);

        % Labels
        ei_addblocklabel(0, h/2);
        ei_selectlabel(0, h/2); ei_setblockprop('FR4', 0, 0.2, 0); ei_clearselected();

        ei_addblocklabel(0, H_box - 2.0);
        ei_selectlabel(0, H_box - 2.0); ei_setblockprop('Air', 0, 0.5, 0); ei_clearselected();

        % Ground along y = 0
        ei_selectsegment(0, 0);
        ei_selectsegment(-W_sub/2 - 1, 0);
        ei_selectsegment( W_sub/2 + 1, 0);
        ei_setsegmentprop('', 0.2, 0, 0, 0, 'Ground'); ei_clearselected();

        % Outer Box Boundary
        ei_selectsegment(0, H_box);
        ei_selectsegment(-W_box/2, H_box/2);
        ei_selectsegment( W_box/2, H_box/2);
        ei_setsegmentprop('V_zero', 0.5, 0, 0, 0, '<None>'); ei_clearselected();
    end

    ei_saveas(filepath);
    ei_close();
end