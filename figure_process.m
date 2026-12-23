function show_frame = figure_process(config)
% Display particle motion and the bases incorporated at each backbone.

window = figure('Name', 'Particle motion and incorporation', ...
    'NumberTitle', 'off', 'Color', 'w', 'Position', [80 80 940 660]);
layout = tiledlayout(window, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(layout, [2 1]);
hold(ax, 'on')
xlim(ax, [0, config.box_width])
ylim(ax, [0, max(config.box_height, config.num_cycles) + 1])
xlabel(ax, 'x')
ylabel(ax, 'y')
colors = [0.10, 0.47, 0.70; 0.83, 0.38, 0.04; 0.13, 0.55, 0.35; 0.56, 0.27, 0.66];
letters = 'ATCG';
particles = gobjects(1, 4);
for i = 1:numel(letters)
    particles(i) = scatter(ax, NaN, NaN, 14, colors(i, :), 'filled', ...
        'DisplayName', letters(i));
end
sites = plot(ax, NaN, NaN, 'kx', 'Clipping', 'off', 'DisplayName', 'Open site');
filled = scatter(ax, NaN, NaN, 70, 'filled', 'MarkerEdgeColor', 'k', ...
    'Clipping', 'off', 'HandleVisibility', 'off');
plot(ax, NaN, NaN, 'ko', 'MarkerFaceColor', [0.8 0.8 0.8], ...
    'DisplayName', 'Incorporated base')
legend(ax, 'Location', 'southoutside', 'Orientation', 'horizontal')
heading = title(ax, '');

% Rows are synthesis cycles, columns are backbone indices. Zero stays white.
history = zeros(config.num_cycles, config.num_backbone);
seq_ax = nexttile(layout);
seq_map = imagesc(seq_ax, history, [0 4]);
colormap(seq_ax, [1 1 1; colors])
set(seq_ax, 'YDir', 'normal')
xlabel(seq_ax, 'Backbone index')
ylabel(seq_ax, 'Cycle')
title(seq_ax, 'Incorporation history')
show_frame = @draw_frame;

    function draw_frame(positions, types, fixed, backbone, occupied, cycle, step, dna_seq)
        if ~isgraphics(window)
            return
        end
        complete = all(occupied);
        for j = 1:numel(letters)
            keep = ~complete & ~fixed & (types(:) == letters(j));
            set(particles(j), 'XData', positions(keep, 1), 'YData', positions(keep, 2))
        end
        set(sites, 'XData', backbone(~occupied, 1), 'YData', backbone(~occupied, 2))

        % Use the actual sequence at each site, without moving model particles.
        added = occupied & (history(cycle, :)' == 0);
        if step == 0
            set(filled, 'Visible', 'off')
        elseif any(added)
            bases = cellfun(@(seq) seq(end), dna_seq(added));
            [~, codes] = ismember(bases, letters);
            history(cycle, added) = codes(:)';
            set(seq_map, 'CData', history)
            set(filled, 'XData', backbone(occupied, 1), 'YData', backbone(occupied, 2), ...
                'CData', colors(history(cycle, occupied), :), 'Visible', 'on')
        end

        if complete
            phase = 'Cycle complete';
        elseif step >= config.incorporation_start_step
            phase = 'Incorporation';
        else
            phase = 'Particle motion';
        end
        heading.String = sprintf('%s    Cycle %d/%d    Step %d    Filled %d/%d', ...
            phase, cycle, config.num_cycles, step, nnz(occupied), numel(occupied));
        if complete
            drawnow
            pause(1)
        elseif step == 0 || any(added)
            drawnow
        else
            drawnow limitrate
        end
    end
end
