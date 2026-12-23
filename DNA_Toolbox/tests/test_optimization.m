function test_optimization()
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);

options.config = struct( ...
    'num_cycles', 10, ...
    'num_backbone', 50, ...
    'total_base', 600, ...
    'box_width', 400, ...
    'box_height', 30, ...
    'incorporation_start_step', 50);

options.opti = struct( ...
    'A_range', [.25 .28], ...
    'G_range', .25, ...
    'T_range', .25, ...
    'num_iter', 2);

options.save = false;

previous_rng = rng;
restore_rng = onCleanup(@() rng(previous_rng));

rng(7)

%% 1. Optimization

[result, file] = main('optimization', options);

assert(isempty(file))
assert(numel(result.all_scores) == 4)

scores = reshape(result.all_scores, 2, 2);

assert(all(isfinite(scores(:))))
assert(abs(result.best_score - min(mean(scores, 1))) < 1e-12)

assert(numel(result.best_params) == 4)
assert(numel(result.best_seq) == 50)
assert(all(cellfun(@numel, result.best_seq) == 10))

disp('Optimization test passed.')


%% 2. Invalid parameters

bad = options;
bad.opti.num_cycles = 1;

check_error(@() main('optimization', bad), 'DNA:Config')

disp('All optimization tests passed.')

end


function check_error(f, expected_id)

try
    f();
catch exception
    assert(strcmp(exception.identifier, expected_id), ...
        exception.message)
    return
end

error('Expected %s.', expected_id)

end