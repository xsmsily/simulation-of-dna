function pos = init_bp_position_junyun(n,width,height,radius)
% Keep the legacy sample order, including indices in the zeroed triangle.
y0 = height * 0.65;
pos = [rand(n,1)*width, y0+rand(n,1)*(height-y0)];
for attempt = 1:2000
    distances = squareform(pdist(pos));
    [rows,~] = find(triu(distances,1) < 2*radius);
    if isempty(rows), break; end
    % Each column contains the same pair as two consecutive scalar rand calls.
    draws = rand(2,numel(rows));
    pos(rows,1) = draws(1,:)'*width;
    pos(rows,2) = y0+draws(2,:)'*(height-y0);
end
end
