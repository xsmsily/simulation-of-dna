function [new_positions, occupied_grid] = collision_detection_new( ...
    total_bases, ...
    old_positions, ...
    new_positions, ...
    fixed_bases, ...
    occupied_grid,radius,box_width,box_height)


relative = [
    [-1, -1]; [0, -1]; [1, -1];
    [-1,  0];          [1,  0];
    [-1,  1]; [0,  1]; [1,  1]
];

grid_size_x = ceil(box_width  / radius);
grid_size_y = ceil(box_height / radius);

max_move_distance = 10;

for i = 1:total_bases

    if fixed_bases(i)
        continue;
    end

    old_gx = floor(old_positions(i,1) / radius) + 1;
    old_gy = floor(old_positions(i,2) / radius) + 1;

    old_gx = min(max(old_gx,1),grid_size_x);
    old_gy = min(max(old_gy,1),grid_size_y);

    occupied_grid(old_gy, old_gx) = 0;

    gx = floor(new_positions(i,1) / radius) + 1;
    gy = floor(new_positions(i,2) / radius) + 1;

    gx = min(max(gx,1),grid_size_x);
    gy = min(max(gy,1),grid_size_y);


    if ~occupied_grid(gy, gx)

        occupied_grid(gy, gx) = 1;

    else
        found_empty_spot = false;

        shuffled_relative = relative(randperm(size(relative,1)), :);

        for k = 1:size(shuffled_relative,1)

            nx = gx + shuffled_relative(k,1);
            ny = gy + shuffled_relative(k,2);

            if nx >= 1 && nx <= grid_size_x && ...
               ny >= 1 && ny <= grid_size_y

                if ~occupied_grid(ny, nx)

                    found_empty_spot = true;

                    occupied_grid(ny, nx) = 1;

                    new_positions(i,:) = [(nx-1)*radius + rand*radius, (ny-1)*radius + rand*radius];

                    break;
                end
            end
        end

        if ~found_empty_spot

            angle = rand * 2 * pi;
            move_distance = rand * max_move_distance;

            candidate_position = ...
                new_positions(i,:) + ...
                [move_distance*cos(angle), ...
                 move_distance*sin(angle)];

            candidate_position(1) = ...
                min(max(candidate_position(1),0), box_width);

            candidate_position(2) = ...
                min(max(candidate_position(2),0), box_height);

            new_gx = floor(candidate_position(1)/radius) + 1;
            new_gy = floor(candidate_position(2)/radius) + 1;

            new_gx = min(max(new_gx,1),grid_size_x);
            new_gy = min(max(new_gy,1),grid_size_y);

            occupied_grid(new_gy,new_gx) = 1;

            new_positions(i,:) = candidate_position;

        end
    end
end

end
