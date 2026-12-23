function [result, saved_file] = main(mode, options)
if nargin == 0
    mode = 'test';
end
if nargin < 2 || isempty(options)
    options = struct();
end

mode = validatestring(mode, {'test', 'simulation', 'optimization'});
folder = fileparts(mfilename('fullpath'));
previous_path = path;
restore_path = onCleanup(@() path(previous_path));
addpath(fullfile(folder, 'config'))

saved_file = '';
if strcmp(mode, 'test')
    [config, config_opti] = config_build();
    disp('Simulation parameters (options.config)')
    show_config(config,config_opti)
    disp('Optimization parameters (options.opti)')
    disp(config_opti)
    result = run_process(config, [.25 .25 .25 .25], true);
    disp(result.summary)
    return
end

% 此时 options 一定存在且是标量 struct（除非用户传了非 struct 非 [] 的东西，下面会拦）
if ~isstruct(options) || ~isscalar(options)
    error('DNA:Config', 'Pass options as a scalar struct.')
end

% save 语义：logical 或 路径字符串
should_save = false;
save_target = '';
if isfield(options, 'save')
    s = options.save;
    if islogical(s) && isscalar(s)
        should_save = s;
    elseif ischar(s) || (isstring(s) && isscalar(s))
        should_save = true;
        save_target = char(s);
    else
        error('DNA:Config', ...
            'options.save must be a scalar logical or a char/string path.');
    end
end

override = false;
if isfield(options, 'override')

    validateattributes(options.override, {'logical'}, {'scalar'});

    override = options.override;

end


switch mode
    case 'simulation'
        config = config_build(options);
        config_opti = [];
        
        if override
            config = input_list(mode, config);
        end

        if isfield(options, 'input_ratios')
            result = run_process(config, options.input_ratios);
        else
            result = run_process(config);
        end
       
    case 'optimization'
        
        [config, config_opti] = config_build(options);
        if override
            [config, config_opti] = input_list(mode, config, config_opti);
        end

        result = optimize_dna_synthesis(config, config_opti);
end

if strcmp(mode, 'simulation')
    disp(result.summary)
else
    fprintf('Completed %d model runs. Best mean score: %.6g\n', ...
        numel(result.all_scores), result.best_score)
end

if should_save
    if isempty(save_target)
        saved_file = save_result(mode, result, config, config_opti);
    else
        saved_file = save_result(mode, result, config, config_opti, save_target);
    end
    fprintf('Saved to %s\n', saved_file)
end
end

