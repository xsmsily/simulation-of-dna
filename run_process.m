function result = run_process(config, input_ratios, visualize)
% Simulate one run with the specified input fractions in A T C G order.

if nargin < 2
    input_ratios = [0.3 0.2 0.3 0.2];
end

if nargin < 3
    visualize = false;
end

ratios = dna_choose('ratios', input_ratios);
expected_counts = config.total_base * (ratios / sum(ratios));
counts = floor(expected_counts);
remaining = config.total_base - sum(counts);

if remaining > 0
    [~, order] = sort(expected_counts - counts, 'descend');
    counts(order(1:remaining)) = counts(order(1:remaining)) + 1;
end


on_frame = [];
if visualize
    on_frame = figure_process(config);
end
[result.dna_seq, result.steps] = run_simulation(config, ...
    counts(1), counts(2), counts(3), counts(4), on_frame);
result.summary = dna_choose('generated', result.dna_seq);
result.input_ratios = ratios;
result.input_counts = counts;
result.summary.Input = counts(:) / config.total_base;

end
