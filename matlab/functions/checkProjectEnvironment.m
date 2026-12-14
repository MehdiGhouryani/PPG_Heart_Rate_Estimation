function checkProjectEnvironment()
%CHECKPROJECTENVIRONMENT Fail early when MATLAB dependencies are missing.

if verLessThan('matlab','9.7')
    error('MATLAB R2019b or newer is required by the import-options API.');
end

required = {'readtable','table','writetable','movmean','butter','filtfilt', ...
    'detectImportOptions','isfile','sgtitle'};
missing = {};

for k = 1:numel(required)
    if exist(required{k},'file') == 0 && exist(required{k},'builtin') == 0 && ...
            exist(required{k},'class') == 0
        missing{end+1} = required{k}; %#ok<AGROW>
    end
end

if ~isempty(missing)
    missingText = strjoin(missing,', ');
    if any(ismember(missing,{'butter','filtfilt'}))
        error(['Missing MATLAB functions: %s. Install or enable ' ...
            'the Signal Processing Toolbox, then rerun the project.'],missingText);
    end
    error('Missing required MATLAB functions: %s.',missingText);
end

fprintf('Environment check passed.\n');
end
