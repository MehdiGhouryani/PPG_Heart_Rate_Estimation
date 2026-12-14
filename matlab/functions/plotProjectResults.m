function plotProjectResults(record, channelIndex, detector, comparison, viewWindowSec, outputDir)
%PLOTPROJECTRESULTS Save concise channel, detector, and HR comparison plots.

if numel(viewWindowSec) ~= 2 || any(~isfinite(viewWindowSec)) || ...
        viewWindowSec(2) <= viewWindowSec(1)
    error('viewWindowSec must be a finite [start end] interval.');
end
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

t0 = max(0, viewWindowSec(1));
t1 = min(record.durationSec, viewWindowSec(2));
if t1 <= t0
    error('The requested display window is outside the record or invalid.');
end
sampleMask = record.timeSec >= t0 & record.timeSec <= t1;
sampleIndices = find(sampleMask);
if isempty(sampleIndices)
    error('The requested display window contains no samples.');
end
firstSample = sampleIndices(1);
lastSample = sampleIndices(end);

% Compare all six PPG channels over the same configurable time segment.
fig1 = figure('Name','PPG Channel Overview','Color','w');
for k = 1:numel(record.ppgChannels)
    subplot(6,1,k);
    plot(record.timeSec(sampleMask), record.ppg(sampleMask,k), 'LineWidth',0.7);
    ylabel(record.ppgChannels{k}, 'Interpreter','none');
    grid on;
    if k < numel(record.ppgChannels)
        set(gca,'XTickLabel',[]);
    else
        xlabel('Time (seconds)');
    end
end
sgtitle(sprintf('All PPG Channels — %.1f to %.1f seconds',t0,t1));
print(fig1, fullfile(outputDir,'ppg_channel_overview.png'), '-dpng','-r150');

% Detail: selected PPG, detector threshold, and ECG reference annotations.
peakMask = detector.peakIndices >= firstSample & detector.peakIndices <= lastSample;
fig2 = figure('Name','PPG Detection Diagnostics','Color','w');
subplot(3,1,1);
plot(record.timeSec(sampleMask), record.ppg(sampleMask,channelIndex), ...
    'Color',[0.15 0.35 0.75], 'LineWidth',0.8);
hold on;
plot(record.timeSec(detector.peakIndices(peakMask)), ...
    record.ppg(detector.peakIndices(peakMask),channelIndex), ...
    'rv','MarkerFaceColor','r','MarkerSize',5);
plot(record.timeSec(sampleMask), detector.filteredSignal(sampleMask), ...
    'Color',[0.1 0.55 0.25],'LineWidth',0.8);
hold off;
grid on;
ylabel('Amplitude (a.u.)');
title(sprintf('PPG %s — detected systolic peaks', record.ppgChannels{channelIndex}));
legend('Raw PPG','Detected peaks','Filtered PPG','Location','best');

subplot(3,1,2);
plot(record.timeSec(sampleMask), detector.maPeak(sampleMask), ...
    'Color',[0.15 0.35 0.75],'LineWidth',0.8);
hold on;
plot(record.timeSec(sampleMask), detector.threshold1(sampleMask), ...
    'r--','LineWidth',0.9);
hold off;
grid on;
ylabel('Squared amplitude');
title(sprintf('Event-related moving average (W1=%d, W2=%d samples)', ...
    detector.window1Samples, detector.window2Samples));
legend('MApeak','THR1','Location','best');

subplot(3,1,3);
rMask = record.ecgRPeakIndices >= firstSample & ...
        record.ecgRPeakIndices <= lastSample;
plot(record.timeSec(sampleMask), record.ecg(sampleMask), ...
    'k-','LineWidth',0.75);
hold on;
plot(record.timeSec(record.ecgRPeakIndices(rMask)), ...
    record.ecg(record.ecgRPeakIndices(rMask)), ...
    'rv','MarkerFaceColor','r','MarkerSize',4);
hold off;
grid on;
xlabel('Time (seconds)');
ylabel('ECG (a.u.)');
title('ECG with ECG R-peak annotations (not PPG labels)');
legend('ECG','ECG R peaks','Location','best');
print(fig2, fullfile(outputDir,'ppg_detection_detail.png'), '-dpng','-r150');

% Heart-rate comparison is deliberately interval/window based.
fig3 = figure('Name','Heart Rate Comparison','Color','w');
plot(comparison.windows.WindowCenter_s, comparison.windows.PPG_HR_BPM, ...
    'b-o','LineWidth',1,'MarkerSize',3);
hold on;
plot(comparison.windows.WindowCenter_s, comparison.windows.ECG_HR_BPM, ...
    'k--s','LineWidth',1,'MarkerSize',3);
hold off;
grid on;
xlabel('Time (seconds)');
ylabel('Heart rate (BPM)');
title('PPG-derived vs ECG-derived heart rate (window-level comparison)');
legend('PPG-derived HR','ECG-derived HR','Location','best');
print(fig3, fullfile(outputDir,'heart_rate_comparison.png'), '-dpng','-r150');
end
