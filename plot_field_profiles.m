function plot_field_profiles(results, titleStr)
% PLOT_FIELD_PROFILES Plots |E| or |B| vs. radial position r for one or more heights y.

hold on; grid on;

mode = results(1).type;
legendEntries = cell(1, length(results));

for idx = 1:length(results)
    if mode == 'E'
        plot(results(idx).r, results(idx).Fmag / 1e3, 'LineWidth', 1.8);
        yLabelStr = '|E| [kV/m]';
    else
        plot(results(idx).r, results(idx).Fmag * 1e6, 'LineWidth', 1.8);
        yLabelStr = '|B| [\muT]';
    end
    legendEntries{idx} = sprintf('y = %.2f mm', results(idx).y);
end

xlabel('Radial Position r [mm]');
ylabel(yLabelStr);
title(titleStr);
legend(legendEntries, 'Location', 'best');
hold off;
end