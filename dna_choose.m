function report = dna_choose(mode,data)
% show the input proportions.

switch mode
    case 'ratios'
        report = parse_proportions(data);
    case 'observed'
        data = parse_proportions(data);
        Source = repmat(string(mode),4,1);
        Base = ["A";"T";"C";"G"];
        Observed = double(data(:));
        Reference = repmat(0.25,4,1);
        Deviation = Observed - Reference;
        report = table(Source,Base,Observed,Reference,Deviation);
    case 'generated'
        seq = char(data);
        Base = ["A";"T";"C";"G"];
        Count = arrayfun(@(x)nnz(seq==x),'ATCG')';
        if sum(Count)~=numel(seq), error('DNA:Result','Malformed simulated sequence.'); end
        Simulated = Count/numel(seq);
        report = table(Base,Count,Simulated);
    otherwise
        error('DNA:Report', 'Unknown report type: %s', mode)
end
end

function fractions = parse_proportions(x)
if ischar(x) || (isstring(x) && isscalar(x))
    x = str2double(regexp(strtrim(char(x)),'\s*[,，]\s*|\s+','split'));
end
ok = isnumeric(x) && isreal(x) && isvector(x) && numel(x)==4 && ...
    all(x>=0 & x<=1) && abs(sum(double(x))-1)<=1e-6;
if ~ok
    error('DNA:Input','Expected four A T C G fractions in [0,1] summing to 1.')
end
fractions = double(x(:)');
end

