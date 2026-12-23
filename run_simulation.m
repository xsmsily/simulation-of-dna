function [dna_seq, steps] = run_simulation(config, num_A, num_T, num_C, num_G, on_frame)

if nargin < 6
    on_frame = [];
elseif ~isempty(on_frame) && nargin(on_frame) == 7
    % Preserve callbacks written before the sequence was included.
    previous_frame = on_frame;
    on_frame = @(varargin) previous_frame(varargin{1:7});
end

total_bases = num_A + num_T + num_C + num_G;

binding_weights = config.binding_weights;
dt = config.dt;
m = config.m;
sigma = config.sigma;
radius = config.radius;
lambda = config.lambda;
dist_threshold = config.dist_threshold;
r0 = config.r0;
box_width = config.box_width;
box_height = config.box_height;
num_cycles = config.num_cycles;
num_backbone = config.num_backbone;
backbone_interval = config.backbone_interval;
affinity = config.affinity;
steps = zeros(num_cycles,1);
limit = config.max_steps;


base_types_list = ['A', 'T', 'C', 'G'];

dna_seq = cell(num_backbone, 1);
bone_positions = init_position_dnaBackbone(num_backbone, backbone_interval);

for cycle = 1:num_cycles
    base_types = [repmat('A', 1, num_A), repmat('T', 1, num_T), ...
        repmat('C', 1, num_C), repmat('G', 1, num_G)];
    base_types = base_types(randperm(total_bases));

    fixed_bases = false(total_bases, 1);
    occupied = false(num_backbone, 1);

    unoccupied_count = num_backbone;
    base_positions = init_bp_position_junyun(total_bases, box_width, box_height, radius);
    occupied_grid = build_occupied_grid(base_positions, fixed_bases, box_width, box_height, radius);

    if ~isempty(on_frame)
        on_frame(base_positions, base_types, fixed_bases, bone_positions, occupied, cycle, 0, dna_seq)
    end
    count = 1;

    while unoccupied_count > 0
        if count > limit
            error('DNA:StepLimit','Cycle %d exceeded %d steps with %d positions unfilled.',cycle,limit,unoccupied_count)
        end
        theta = 2 * pi * rand(total_bases, 1);
        brownian_magnitude = sigma * randn(total_bases, 1);
        brownian_velocity = [brownian_magnitude .* cos(theta), brownian_magnitude .* sin(theta)];

        new_positions = base_positions;

        if cycle == 1
            new_positions(~fixed_bases, :) = base_positions(~fixed_bases, :) + brownian_velocity(~fixed_bases, :) * dt;
        else
            force = force_attraction_calu2(base_types,bone_positions,base_positions,dna_seq,total_bases,fixed_bases,affinity,occupied,lambda, dist_threshold,r0);
            new_positions(~fixed_bases, :) = base_positions(~fixed_bases, :) + brownian_velocity(~fixed_bases, :) * dt + ...
                (force(~fixed_bases, :) / (2 * m)) * dt^2 ;
        end

        for i = 1:total_bases
            if fixed_bases(i)
                continue;
            end

            if new_positions(i,1) > box_width
                new_positions(i,1) = box_width - (new_positions(i,1) - box_width);
            end

            if new_positions(i,1) < 0
                new_positions(i,1) = -new_positions(i,1);
            end

            new_positions(i,2) = mod(new_positions(i,2),box_height);
        end

        [new_positions, occupied_grid] = collision_detection_new( ...
            total_bases, base_positions, ...
            new_positions, fixed_bases,occupied_grid,radius,box_width,box_height);

        base_positions = new_positions;

        if count >= config.incorporation_start_step

            for i = 1:num_backbone
                if ~occupied(i)
                    distances = vecnorm(base_positions - bone_positions(i,:), 2, 2);
                    candidate_idx = find(distances < config.binding_distance & ~fixed_bases);

                    if isempty(candidate_idx)
                        continue;
                    end

                    candidate_types = base_types(candidate_idx);
                    prob_vector = zeros(size(candidate_idx));

                    for k = 1:length(candidate_idx)
                        type = candidate_types(k);
                        prob_vector(k) = binding_weights(base_types_list == type);
                    end

                    s = sum(prob_vector);

                    if s <= 0 || any(isnan(prob_vector))
                        continue;
                    end

                    prob_vector = prob_vector / s;

                    selected_local_idx = randsample(1:length(candidate_idx), 1, true, prob_vector);
                    selected_idx = candidate_idx(selected_local_idx);

                    base_type = base_types(selected_idx);
                    dna_seq{i} = [dna_seq{i}, base_type];
                    occupied(i) = true;
                    fixed_bases(selected_idx) = true;
                    unoccupied_count = unoccupied_count - 1;
                end
            end
        end

        occupied_grid = build_occupied_grid(base_positions, fixed_bases, box_width, box_height, radius);

        if ~isempty(on_frame)
            on_frame(base_positions, base_types, fixed_bases, bone_positions, occupied, cycle, count, dna_seq)
        end
        count = count + 1;

    end

    steps(cycle) = count - 1;
    if isfield(config,'verbose') && config.verbose
        fprintf('Cycle %d/%d finished in %d steps.\n',cycle,num_cycles,steps(cycle))
    end
    bone_positions = position_of_dnaBackbone(bone_positions);

end

end
