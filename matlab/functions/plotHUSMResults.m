function plotHUSMResults(examples,r,d,ev,hr,refHR,viewSec,outDir)
%PLOTHUSMRESULTS Save time-based reference, processing, and evaluation figures.
if numel(viewSec) ~= 2 || any(~isfinite(viewSec)) || viewSec(1) < 0 || ...
        viewSec(2) <= viewSec(1) || ...
        any(cellfun(@(x) viewSec(1) >= x.durationSec,examples))
    error('Invalid display window in seconds.');
end
phases = ["rest","balke","recovery"];
titles = ["Rest","Treadmill","Recovery"];
fig = figure('Color','w','Position',[100 100 1100 800]);
for k = 1:3
    e = examples{find(cellfun(@(x) x.phase == phases(k),examples),1)};
    subplot(3,1,k);
    plot(e.timeSec,e.ppg,'b'); hold on;
    p = e.referenceIndices;
    plot(e.timeSec(p),e.ppg(p),'ro','MarkerSize',5);
    xlim([viewSec(1),min(viewSec(2),e.durationSec)]);
    title(titles(k)); xlabel('Time (s)'); ylabel('IR (1 - raw IR)'); grid on;
    legend('PPG','Manual annotation','Location','best');
end
sgtitle('HUSM: three phases with reference systolic peaks');
print(fig,fullfile(outDir,'ppg_annotations.png'),'-dpng','-r150'); close(fig);

lim = [viewSec(1),min(viewSec(2),r.durationSec)];
t = r.timeSec;
fig = figure('Color','w','Position',[100 100 1100 900]);
subplot(4,1,1); plot(t,d.filteredSignal); title('Butterworth 0.5–8 Hz'); ylabel('Filtered');
subplot(4,1,2); plot(t,d.squaredSignal); title('Clipped and squared'); ylabel('Amplitude squared');
subplot(4,1,3); plot(t,d.maPeak,'b',t,d.threshold1,'r--');
title('Moving average and dynamic threshold'); ylabel('Amplitude squared');
legend('MApeak','THR1','Location','best');
subplot(4,1,4); stairs(t,double(d.candidateMask)); ylim([-0.1 1.1]);
title('Candidate blocks'); ylabel('Candidate');
for k = 1:4
    subplot(4,1,k); xlim(lim); xlabel('Time (s)'); grid on;
end
sgtitle('Elgendi detector — intermediate stages');
print(fig,fullfile(outDir,'ppg_processing.png'),'-dpng','-r150'); close(fig);

fig = figure('Color','w','Position',[100 100 1100 650]);
subplot(2,1,1); hSignal = plot(t,r.ppg,'k'); hold on;
p = ev.matchedReferenceIndices; q = ev.matchedDetectedIndices;
fp = setdiff(d.peakIndices,q); fn = setdiff(r.referenceIndices,p);
hReference = plot(nan,nan,'bo','MarkerSize',7);
hTrue = plot(nan,nan,'gx','MarkerSize',7,'LineWidth',1.2);
hFalsePositive = plot(nan,nan,'rv','MarkerSize',7,'MarkerFaceColor','r');
hFalseNegative = plot(nan,nan,'ms','MarkerSize',7,'LineWidth',1.2);
if ~isempty(p), set(hReference,'XData',t(p),'YData',r.ppg(p)); end
if ~isempty(q), set(hTrue,'XData',t(q),'YData',r.ppg(q)); end
if ~isempty(fp), set(hFalsePositive,'XData',t(fp),'YData',r.ppg(fp)); end
if ~isempty(fn), set(hFalseNegative,'XData',t(fn),'YData',r.ppg(fn)); end
xlim(lim); xlabel('Time (s)'); ylabel('IR (1 - raw IR)'); grid on;
legend([hSignal,hReference,hTrue,hFalsePositive,hFalseNegative], ...
    {'PPG','Matched reference','TP detection','FP detection','FN reference'}, ...
    'Location','best');
title(sprintf('Detection: %.1f–%.1f s shown | Full-record TP %d | FP %d | FN %d', ...
    lim(1),lim(2),ev.TP,ev.FP,ev.FN));
subplot(2,1,2);
plot(refHR.intervalTimesSec,refHR.bpm,'b-o','MarkerSize',3); hold on;
plot(hr.intervalTimesSec,hr.bpm,'r-x','MarkerSize',3);
xlabel('Time (s)'); ylabel('Pulse rate (BPM)'); grid on;
legend('Annotation-derived','Detected','Location','best');
title('Pulse rate from consecutive PPG peaks');
print(fig,fullfile(outDir,'ppg_detection.png'),'-dpng','-r150'); close(fig);
end
