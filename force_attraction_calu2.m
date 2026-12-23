function force_attraction = force_attraction_calu2( ...
    base_types, bone_positions, base_positions, ...
    dna_seq, total_bases, fixed_bases, affinity, occupied,lambda, dist_thresold,r0)


weight_template = [0.4, 0.2, 0.2, 0.1, 0.1];

dist_matrix = pdist2(base_positions, bone_positions);
[sorted_distances, sorted_indices] = mink(dist_matrix, 5, 2);
force_attraction = zeros(total_bases, 2);
grid_k = size(sorted_indices, 2);

for i = 1:total_bases

    if fixed_bases(i)
        continue;
    end

    base_i = base_types(i);

    k_nearest = min(5, grid_k);

    nearest_indices   = sorted_indices(i, 1:k_nearest);
    nearest_distances = sorted_distances(i, 1:k_nearest);

    min_dist = nearest_distances(1);

    if min_dist > dist_thresold
        continue;
    end

    valid_affinities = [];
    valid_directions  = [];
    valid_weights     = [];

    for j = 1:k_nearest

        bone_idx = nearest_indices(j);

        if occupied(bone_idx)
            continue;
        end

        if isempty(dna_seq{bone_idx})
            continue;
        end

        prev_base = dna_seq{bone_idx}(end);
        pair_type = [prev_base, base_i];

        valid_affinities(end+1) = affinity.(pair_type);

        direction = bone_positions(bone_idx,:) - base_positions(i,:);

        d = norm(direction);
        if d < 1e-12
            direction = [1, 1];
        else
            direction = direction / d;
        end

        valid_directions = [valid_directions; direction];
        valid_weights(end+1) = weight_template(j);

    end

    if ~isempty(valid_affinities)

        valid_weights = valid_weights / sum(valid_weights);

        affinity_bias = sum(valid_affinities .* valid_weights);

        weighted_direction = sum(valid_directions .* valid_weights', 1);

        if norm(weighted_direction) < 1e-12
            weighted_direction = [0, 0];
        else
            weighted_direction = weighted_direction / norm(weighted_direction);
        end

        force_attraction(i,:) = lambda * affinity_bias * exp(-lambda * min_dist / r0) * weighted_direction;

    end
end

end
