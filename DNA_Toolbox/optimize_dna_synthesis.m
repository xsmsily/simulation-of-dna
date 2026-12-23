function result = optimize_dna_synthesis(config, config_opti)

ideal_frequencies = [0.25; 0.25; 0.25; 0.25];

all_scores = [];

best_score = inf;

best_p = [];

best_s = [];
best_run_score = inf;

G_range = config_opti.G_range;
T_range = config_opti.T_range;
A_range = config_opti.A_range;

num_iter = config_opti.num_iter;

epsilon = config_opti.epsilon;

total_base = config.total_base;


for G = G_range
    for T = T_range
        for A = A_range
            C_ratio = 1 - G - T - A;

            if C_ratio < 0
                continue;
            end

            num_G = round(total_base * G);
            num_T = round(total_base * T);
            num_A = round(total_base * A);
            num_C = round(total_base * C_ratio);

            total_score = 0;
            representative_score = inf;

            for n = 1:num_iter

                dna_seq = run_simulation(config, num_A, num_T, num_C, num_G);

                current_run_score = evaluate_sequence(dna_seq, ideal_frequencies, epsilon);

                all_scores(end+1) = current_run_score;

                total_score = total_score + current_run_score;
                % Retain an actual run, without changing the mean-based objective.
                if current_run_score < representative_score
                    representative_score = current_run_score;
                    representative = dna_seq;
                end

            end

            avg_score = total_score / num_iter;

            if avg_score < best_score

                best_score = avg_score;
                best_s = representative;
                best_run_score = representative_score;

                best_p = [num_A, num_T, num_C, num_G];

            end
        end
    end

end

if isempty(best_p)
    error('DNA:NoResults','No valid model scores. Check the search configuration.')
end
result.best_score = best_score;
result.best_run_score = best_run_score;

result.best_params = best_p;

result.best_seq = best_s;

result.all_scores = all_scores;

end


function score= evaluate_sequence(dna_seq,ideal_frequencies, epsilon)

num_backbone = length(dna_seq);
seq_length = length(dna_seq{1});
base_counts = zeros(4, seq_length);
base_types = 'ATCG';

for i = 1:num_backbone
    seq = dna_seq{i};
    
    for j = 1:seq_length
        base = seq(j);
        idx = find(base_types == base);
        base_counts(idx, j) = base_counts(idx, j) + 1;
    end

end

base_frequencies = base_counts / num_backbone;

kl_value = base_frequencies .* log((base_frequencies + epsilon) ./ ideal_frequencies);

score = mean(sum(kl_value, 1));

end

