function filename = save_result(mode, result, config, config_opti, target)
% Save a MAT file.
% target omitted/empty : output/ beside main.m, random name
% target is a folder   : save into that folder, random name
% target ends with .mat: save exactly to that path

if nargin < 5 || isempty(target)
    folder = fullfile(fileparts(mfilename('fullpath')), 'output');
    [~, id] = fileparts(tempname(folder));
    filename = fullfile(folder, sprintf('%s_%s.mat', mode, id));
else
    target = char(target);
    if endsWith(lower(target), '.mat')
        % 完整文件路径
        filename = target;
        folder = fileparts(filename);
        if isempty(folder)
            folder = pwd;
            filename = fullfile(folder, filename);
        end
    else
        % 目录（可能存在也可能不存在）
        folder = target;
        [~, id] = fileparts(tempname(folder));
        filename = fullfile(folder, sprintf('%s_%s.mat', mode, id));
    end
end

if ~isfolder(folder)
    mkdir(folder)
end

if strcmp(mode, 'simulation')
    dna_seq = result.dna_seq;
    save(filename, 'result', 'config', 'dna_seq')
else
    save(filename, 'result', 'config', 'config_opti')
end
end