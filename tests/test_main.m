function test_main()
% Exercise the public modes with a small model and check the nested inputs.
options.config = struct( ...
    'num_cycles', 10, ...
    'num_backbone', 50, ...
    'total_base', 600, ...
    'box_width', 400, ...
    'box_height', 30, ...
    'incorporation_start_step', 50);
options.opti = struct('A_range', [.25 .28], 'G_range', .25, 'T_range', .25, 'num_iter', 2);
options.observed = '0.2，0.3,0.3 0.2';
options.save = false;

previous_rng = rng;
restore_rng = onCleanup(@() rng(previous_rng));
rng(7)
[result, file] = main('simulation', options);
assert(isempty(file) && numel(result.dna_seq) == 5)
assert(all(cellfun(@numel, result.dna_seq) == 3))
assert(numel(result.steps) == 3 && all(result.steps >= 5))
assert(sum(result.summary.Count) == 15)
assert(isequal(result.summary.Observed, [.2; .3; .3; .2]))

unequal = options;
unequal.config.total_base = 21;
unequal.input_ratios = [0.4 0.3 0.2 0.1];
ratio_result = main('simulation', unequal);
assert(isequal(ratio_result.input_counts, [9 6 4 2]))
assert(all(ratio_result.summary.Input == [9;6;4;2]/21))
unequal.input_ratios = [0 1 0 0];
ratio_result = main('simulation', unequal);
assert(all(ratio_result.summary.Count == [0;15;0;0]))

rng(7)
optimum = main('optimization', options);
scores = reshape(optimum.all_scores, 2, 2);
assert(all(isfinite(scores(:))))
assert(abs(optimum.best_score - min(mean(scores, 1))) < 1e-12)

bad = options;
bad.config.num_iter = 1;
check_error(@() main('simulation', bad), 'DNA:Config')
bad = options;
bad.opti.num_cycles = 1;
check_error(@() main('optimization', bad), 'DNA:Config')
bad = options;
bad.observed = [1 0 0 .1];
check_error(@() main('simulation', bad), 'DNA:Input')

disp('Simulation, optimization, and configuration checks passed.')
end

function check_error(f, expected_id)
try
    f();
catch exception
    assert(strcmp(exception.identifier, expected_id), exception.message)
    return
end
error('Expected %s.', expected_id)
end
