function affinity = calu_affinity(affinity)



values = struct2array(affinity);

min_val = min(values);
max_val = max(values);

fields = fieldnames(affinity);
for i = 1:length(fields)
    key = fields{i};
    
%     affinity.(key) = 0.4 * (affinity.(key) - min_val) / (max_val - min_val);
    affinity.(key) = (affinity.(key) - min_val) / (max_val - min_val);
    
end
end
