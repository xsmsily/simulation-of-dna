function test_simulation()

root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);

options.config = struct( ...
    'num_cycles', 10, ...
    'num_backbone', 50, ...
    'total_base', 600, ...
    'box_width', 400, ...
    'box_height', 30, ...
    'incorporation_start_step', 50);

options.save = false;

previous_rng = rng;
restore_rng = onCleanup(@() rng(previous_rng));

rng(7)

%% 1. Default input ratios

[result, file] = main('simulation', options);

assert(isempty(file))
assert(numel(result.dna_seq) == 50)
assert(all(cellfun(@numel, result.dna_seq) == 10))
assert(numel(result.steps) == 10)
assert(all(result.steps >= 50))
assert(sum(result.summary.Count) == 500)

assert(isequal(result.input_ratios, [0.3 0.2 0.3 0.2]))
assert(isequal(result.input_counts, [180 120 180 120]))

disp('Default simulation passed.')


%% 2. Custom input ratios

custom = options;
custom.input_ratios = [0.4 0.3 0.2 0.1];

result = main('simulation', custom);

assert(isequal(result.input_counts, [240 180 120 60]))
assert(sum(result.summary.Count) == 500)

disp('Custom input ratios passed.')


%% 3. Single nucleotide input

custom.input_ratios = [0 1 0 0];

result = main('simulation', custom);

assert(isequal(result.input_counts, [0 600 0 0]))
assert(all(result.summary.Count == [0;500;0;0]))

disp('Single nucleotide simulation passed.')


%% 4. Invalid parameters

bad = options;
bad.config.num_iter = 1;

check_error(@() main('simulation', bad), 'DNA:Config')

bad = options;
bad.input_ratios = [1 0 0 0.1];

check_error(@() main('simulation', bad), 'DNA:Input')

disp('All simulation tests passed.')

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