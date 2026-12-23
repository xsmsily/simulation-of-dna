function [config, config_opti] = config_build(options)

if nargin == 0
    options = struct();
end

if ~isstruct(options) || ~isscalar(options)
    error('DNA:Config', 'Pass options as a scalar struct.');
end

allowed_fields = {'config', 'opti', 'override', ...
                  'save', 'input_ratios'};

if ~isempty(setdiff(fieldnames(options), allowed_fields))
    error('DNA:Config', 'Unknown options field.');
end

[config, config_opti] = config_default();


if isfield(options, 'config')
    config = merge_fields(config, options.config);
end


if nargout > 1

    if isfield(options, 'opti')
        config_opti = merge_fields(config_opti, options.opti);
    end

    [config, config_opti] = config_check(config, config_opti);

else

    config = config_check(config);

end

end


function defaults = merge_fields(defaults, overrides)

if ~isstruct(overrides) || ~isscalar(overrides)
    error('DNA:Config', 'Each options section must be a scalar struct.');
end

fields = fieldnames(overrides);

for i = 1:numel(fields)

    key = fields{i};

    if ~isfield(defaults, key)
        error('DNA:Config', 'Unknown field: %s', key);
    end

    defaults.(key) = overrides.(key);

end

end