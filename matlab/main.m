%% HUSM PPG — dataset, Elgendi detector, evaluation
clear; clc; close all;
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'matlab','functions'),fullfile(root,'tests'));
checkProjectEnvironment();
run_tests();

%% 1. Data
cfg.dataDir = fullfile(root,'data','raw','husm');
cfg.resultsDir = fullfile(root,'results','husm');
cfg.recordIndex = 1;      % Choose a record (1–66).
cfg.viewWindowSec = [0 10];
cfg.toleranceSec = 0.05;
cfg.algorithm = struct('lowHz',0.5,'highHz',8,'filterOrder',2, ...
    'w1Sec',0.111,'w2Sec',0.667,'beta',0.02,'segmentSec',60);

files = dir(fullfile(cfg.dataDir,'**','ppg.csv'));
[~,order] = sort({files.folder});
files = files(order);
n = numel(files);
assert(n == 66,'Expected all 66 HUSM signal files; found %d.',n);
assert(isscalar(cfg.recordIndex) && cfg.recordIndex == fix(cfg.recordIndex) && ...
    cfg.recordIndex >= 1 && cfg.recordIndex <= n,'Invalid recordIndex.');

records = cell(n,1);
for k = 1:n
    records{k} = loadHUSMRecord(files(k).folder);
end
groups = string(cellfun(@(r) char(r.group),records,'UniformOutput',false));
phases = string(cellfun(@(r) char(r.phase),records,'UniformOutput',false));
subjects = groups + "/" + string(cellfun(@(r) char(r.subject),records,'UniformOutput',false));
referenceCount = cellfun(@(r) numel(r.referenceIndices),records);
assert(numel(unique(subjects)) == 22,'Expected 22 subjects.');
assert(sum(groups == "health") == 33 && sum(groups == "dpoc") == 33, ...
    'Unexpected HUSM group distribution.');
assert(all(ismember(phases,["rest","balke","recovery"])) && ...
    all(arrayfun(@(s) sum(phases == s),["rest","balke","recovery"]) == 22), ...
    'Unexpected HUSM phase distribution.');
for subject = unique(subjects)'
    assert(numel(unique(phases(subjects == subject))) == 3 && ...
        sum(subjects == subject) == 3,'Incomplete subject protocol.');
end
assert(sum(referenceCount) == 6572, ...
    'Expected 6572 published peak annotations; found %d.',sum(referenceCount));
fprintf('HUSM audit: %d records | %d subjects | %d reference peaks | 200 Hz\n', ...
    n,numel(unique(subjects)),sum(referenceCount));

%% 2. Detector and 3. Evaluation (fixed paper parameters)
values = nan(n,12);
timingSumMs = zeros(n,1);
for k = 1:n
    r = records{k};
    params = cfg.algorithm;
    params.segmentSec = r.sampleCount/r.Fs; % One alpha per complete record.
    [peaks,detector] = detectSystolicPeaks(r.ppg,r.Fs,params);
    ev = evaluatePeakDetection(peaks,r.referenceIndices,r.Fs,cfg.toleranceSec);
    hr = estimateHeartRate(peaks,r.Fs);
    refHR = estimateHeartRate(r.referenceIndices,r.Fs);
    values(k,:) = [r.sampleCount,numel(peaks),ev.TP,ev.FP,ev.FN, ...
        100*ev.sensitivity,100*ev.positivePredictivity,100*ev.paperScore, ...
        ev.meanAbsTimingErrorMs,hr.meanBpm,refHR.meanBpm, ...
        abs(hr.meanBpm-refHR.meanBpm)];
    timingSumMs(k) = 1000*sum(abs(ev.timingErrorSec));
    if k == cfg.recordIndex
        selectedRecord = r;
        selectedDetector = detector;
        selectedEvaluation = ev;
        selectedHR = hr;
        selectedReferenceHR = refHR;
    end
end
recordIndex = (1:n)';
perRecord = [table(recordIndex,groups,phases,referenceCount, ...
    'VariableNames',{'Record','Group','Phase','ReferencePeaks'}), ...
    array2table(values,'VariableNames',{'Samples','DetectedPeaks','TP','FP','FN', ...
    'Sensitivity_pct','PositivePredictivity_pct','PaperScore_pct', ...
    'MeanAbsTimingError_ms','MeanHR_BPM','ReferenceMeanHR_BPM','HRAbsError_BPM'})];
assert(all(perRecord.TP+perRecord.FN == perRecord.ReferencePeaks) && ...
    all(perRecord.TP+perRecord.FP == perRecord.DetectedPeaks),'Peak count mismatch.');

% Pooled metrics from counts, not averages of per-record percentages.
names = ["All";"Healthy";"Cardiopulmonary";"Rest";"Walk";"Recovery"];
masks = [true(n,1),groups=="health",groups=="dpoc", ...
    phases=="rest",phases=="balke",phases=="recovery"];
summaryValues = nan(numel(names),10);
for k = 1:numel(names)
    m = masks(:,k);
    tp = sum(perRecord.TP(m)); fp = sum(perRecord.FP(m)); fn = sum(perRecord.FN(m));
    se = 100*tp/(tp+fn); pp = 100*tp/(tp+fp);
    summaryValues(k,:) = [sum(m),sum(referenceCount(m)),tp,fp,fn,se,pp, ...
        (se+pp)/2,sum(timingSumMs(m))/tp,mean(perRecord.HRAbsError_BPM(m),'omitnan')];
end
summary = [table(names,'VariableNames',{'Group'}), ...
    array2table(summaryValues,'VariableNames',{'Records','ReferencePeaks','TP','FP','FN', ...
    'Sensitivity_pct','PositivePredictivity_pct','PaperScore_pct', ...
    'MeanAbsTimingError_ms','HR_MAE_BPM'})];

%% Figures and outputs
if ~isfolder(cfg.resultsDir), mkdir(cfg.resultsDir); end
sameSubject = records(subjects == subjects(cfg.recordIndex));
plotHUSMResults(sameSubject,selectedRecord,selectedDetector, ...
    selectedEvaluation,selectedHR,selectedReferenceHR,cfg.viewWindowSec,cfg.resultsDir);
writetable(perRecord,fullfile(cfg.resultsDir,'per_record.csv'));
writetable(summary,fullfile(cfg.resultsDir,'summary.csv'));
save(fullfile(cfg.resultsDir,'analysis_results.mat'),'cfg','perRecord','summary', ...
    'selectedRecord','selectedDetector','selectedEvaluation','selectedHR','selectedReferenceHR');

disp(summary);
fprintf('HUSM result: TP %d | FP %d | FN %d | SE %.2f%% | +P %.2f%% | HR MAE %.2f BPM\n', ...
    summary.TP(1),summary.FP(1),summary.FN(1),summary.Sensitivity_pct(1), ...
    summary.PositivePredictivity_pct(1),summary.HR_MAE_BPM(1));
fprintf('External validation on HUSM; not original Elgendi cohort reproduction.\n');
