function [config, config_opti] = input_list(mode, config, config_opti)

if nargin < 3
    config_opti = [];
end


while true

    user_config = input('Enter parameter structure: ');

    if ~isstruct(user_config) || ~isscalar(user_config)
        disp('Please enter a scalar structure.');
        continue;
    end

    % 建立临时配置
    temp_config = config;
    temp_opti = config_opti;

    fields = fieldnames(user_config);

    for i = 1:length(fields)

        key = fields{i};

        if isfield(config, key)

            temp_config.(key) = user_config.(key);

        elseif strcmp(mode, 'optimization') && isfield(config_opti, key)

            temp_opti.(key) = user_config.(key);

        end

    end


    try
        switch mode

            case 'simulation'
                config = config_check(temp_config);

            case 'optimization'
                [config, config_opti] = config_check(temp_config, temp_opti);

        end

        break;

    catch ME

        disp(ME.message);
        disp('Please re-enter the parameters.');

    end

end

end