function grid = build_occupied_grid(pos, fixed, width, height, radius)
% Sparse occupancy keeps the same cell coordinates and boolean semantics.
nx = ceil(width/radius);
ny = ceil(height/radius);
cells = floor(pos(~fixed,:)/radius)+1;
x = min(max(cells(:,1),1),nx);
y = min(max(cells(:,2),1),ny);
grid = sparse(y,x,true(size(x)),ny,nx);
end
