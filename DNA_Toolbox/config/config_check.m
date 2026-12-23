function [config, config_opti] = config_check(config, config_opti)
% Check the merged settings, including constraints across fields.
integer_fields = {'num_cycles', 'num_backbone', 'total_base', ...
    'incorporation_start_step', 'max_steps'};

for key = string(fieldnames(config))'
    if any(key == ["binding_weights", "affinity"])
        continue
    end
    attributes = {'scalar', 'real', 'finite', 'positive'};
    if ismember(char(key), integer_fields)
        attributes{end+1} = 'integer';
    end
    validateattributes(config.(key), {'numeric'}, attributes, mfilename, char(key))
    config.(key) = double(config.(key));
end
if config.total_base < config.num_backbone || config.max_steps < config.incorporation_start_step
    error('DNA:Size', 'Check total_base and max_steps against num_backbone and incorporation_start_step.')
end
if config.backbone_interval <= 2 * config.radius ...
        || config.box_width < 1 + (config.num_backbone - 1) * config.backbone_interval ...
        || config.num_cycles >= config.box_height + config.binding_distance
    error('DNA:Geometry', 'Inconsistent spacing, box width, or final height.')
end
validateattributes(config.binding_weights, {'numeric'}, ...
    {'vector', 'numel', 4, 'real', 'positive', 'finite'})
config.binding_weights = double(config.binding_weights(:)');
if ~isstruct(config.affinity) || ~isscalar(config.affinity)
    error('DNA:Affinity', 'Expected a scalar affinity struct.')
end
for first = 'ATCG'
    for second = 'ATCG'
        pair = [first, second];
        if ~isfield(config.affinity, pair)
            error('DNA:Affinity', 'Missing affinity for %s.', pair)
        end
        validateattributes(config.affinity.(pair), {'numeric'}, {'scalar', 'real', 'finite'})
    end
end

if nargin == 2
    for key = ["A_range", "T_range", "G_range"]
        values = config_opti.(key);
        validateattributes(values, {'numeric'}, {'nonempty', 'vector', 'real', 'finite', '>=', 0, '<=', 1})
        config_opti.(key) = double(values(:)');
    end
    validateattributes(config_opti.num_iter, {'numeric'}, {'scalar', 'integer', 'positive', 'finite', 'real'})
    validateattributes(config_opti.epsilon, {'numeric'}, {'scalar', 'real', 'finite', 'positive'})
end
end
