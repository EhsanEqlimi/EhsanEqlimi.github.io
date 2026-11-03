function Stats=FnBetaPeakWindowStats(Baseline,DL)
nSubj=numel(Baseline);
nChan=size(Baseline{1},1);
BaselineMean=nan(nSubj,nChan);
DLMean=nan(nSubj,nChan);
NTrial=nan(nSubj,nChan);

for s=1:nSubj
    for ch=1:nChan
        B=Baseline{s}(ch,:);
        D=DL{s}(ch,:);
        Valid=~isnan(B)&~isnan(D);
        if any(Valid)
            BaselineMean(s,ch)=median(B(Valid));
            DLMean(s,ch)=median(D(Valid));
            NTrial(s,ch)=sum(Valid);
        end
    end
end

P=nan(nChan,1);
T=nan(nChan,1);
Effect=nan(nChan,1);
nSub=nan(nChan,1);

for ch=1:nChan
    B=BaselineMean(:,ch);
    D=DLMean(:,ch);
    Valid=~isnan(B)&~isnan(D);
    B=B(Valid);
    D=D(Valid);
    nSub(ch)=numel(B);
    if nSub(ch)>=5
        [~,P(ch),~,StatsT]=ttest(D,B);
        T(ch)=StatsT.tstat;
        Effect(ch)=mean(D-B);
    end
end

% Benjamini-Hochberg FDR
Q=nan(size(P));
ValidP=~isnan(P);
PValid=P(ValidP);
[PSort,SortIdx]=sort(PValid);
m=numel(PSort);
QSort=PSort.*m./(1:m)';
QSort=min(1,QSort);
for k=m-1:-1:1
    QSort(k)=min(QSort(k),QSort(k+1));
end
QValid=nan(size(PValid));
QValid(SortIdx)=QSort;
Q(ValidP)=QValid;

Stats.BaselineMean=BaselineMean;
Stats.DLMean=DLMean;
Stats.NTrial=NTrial;
Stats.P=P;
Stats.Q=Q;
Stats.T=T;
Stats.Effect=Effect;
Stats.nSub=nSub;
Stats.Delta=DLMean-BaselineMean;
end