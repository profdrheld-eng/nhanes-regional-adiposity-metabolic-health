# Post hoc revision analyses, 12 October 2026. See analysis-plan amendment.
suppressPackageStartupMessages(library(survey))
a <- commandArgs(FALSE)
script <- sub('^--file=', '', a[grepl('^--file=', a)])
P <- normalizePath(file.path(dirname(script), '../..'), mustWork=TRUE)
out <- file.path(P, '04_outputs/results')
local_out <- file.path(P, '03_analysis/models')
if (!file.exists(file.path(P, '02_data/derived/harmonized_analysis_data.csv'))) stop('Run 01_build_dataset.R first in an isolated work directory.')
dir.create(out, recursive=TRUE, showWarnings=FALSE)
dir.create(local_out, recursive=TRUE, showWarnings=FALSE)
d<-read.csv(file.path(P,'02_data/derived/harmonized_analysis_data.csv'),na.strings=c('','NA'))
for(v in c('sex','race_ethnicity','cycle','education','smoking'))d[[v]]<-factor(d[[v]])
f<-d[!is.na(d$pooled_fasting_weight)&d$pooled_fasting_weight>0&!is.na(d$SDMVSTRA)&!is.na(d$SDMVPSU),]
options(survey.lonely.psu='adjust')
ds<-svydesign(ids=~SDMVPSU,strata=~SDMVSTRA,weights=~pooled_fasting_weight,nest=TRUE,data=f)
p<-subset(ds,primary_domain);dat<-p$variables;stopifnot(nrow(dat)==3971,sum(dat$metabolic_dysfunction)==1643)
w<-weights(p);med<-dat$lipid_med_proxy %in% TRUE
single<-dat$metabolic_dysfunction_single_lipid_med;meas<-dat$metabolic_dysfunction_measured;primary<-dat$metabolic_dysfunction
lipids<-(dat$LBXTR>=150)+(dat$LBDHDD<ifelse(dat$sex=='Women',50,40))
reconstructed<-pmax(lipids,as.integer(dat$lipid_med_proxy))+dat$high_bp+dat$high_glucose>=2
stopifnot(identical(is.na(single),is.na(reconstructed)),all(single[!is.na(single)]==reconstructed[!is.na(single)]),all(primary[med]))
flags<-list(medication_positive=med,primary_case=primary,single_evaluable=!is.na(single),single_case=single %in% TRUE,single_unknown=is.na(single),lost_under_single=primary&single %in% FALSE,measured_evaluable=!is.na(meas),measured_case=meas %in% TRUE,measured_unknown=is.na(meas),med_positive_no_measured_lipid_abnormality=med&!is.na(lipids)&lipids==0,med_positive_no_other_component=med&!dat$high_bp&!dat$high_glucose)
tab<-do.call(rbind,lapply(c('All','Men','Women'),function(g){k<-if(g=='All')rep(TRUE,nrow(dat)) else dat$sex==g;do.call(rbind,lapply(names(flags),function(n)data.frame(group=g,measure=n,n=sum(flags[[n]][k]),denominator=sum(k),weighted_percent=100*sum(w[k]*flags[[n]][k])/sum(w[k]))))}))
write.csv(tab,file.path(out,'medication_audit.csv'),row.names=FALSE)
# Full cross-classification, including unknown status, exported only as aggregate counts.
catstatus<-function(x)ifelse(is.na(x),'Unknown',ifelse(x,'Case','Noncase'))
ct<-as.data.frame(table(sex=dat$sex,medication=catstatus(dat$lipid_med_proxy),measured_lipids=ifelse(is.na(lipids),'Unknown',lipids),other_components=dat$high_bp+dat$high_glucose,primary=catstatus(primary),single=catstatus(single),measured=catstatus(meas)))
write.csv(ct[ct$Freq>0,],file.path(P,'02_data/derived/medication_crossclassification.csv'),row.names=FALSE)
form<-metabolic_dysfunction~(log_ltr_z+I(log_ltr_z^2)+I(log_ltr_z^3))*sex+splines::ns(RIDAGEYR,df=3)+race_ethnicity+cycle+education+INDFMPIR+smoking+total_fmi
fit<-svyglm(form,design=p,family=quasibinomial());stopifnot(fit$converged,all(is.finite(coef(fit))))
X<-model.matrix(fit);Y<-as.numeric(dat$metabolic_dysfunction);tt<-delete.response(terms(fit));mats<-list()
for(g in c('Men','Women'))for(z in c(0,1)){nd<-droplevels(dat);nd$sex<-factor(g,levels=levels(dat$sex));nd$log_ltr_z<-z;mats[[paste(g,z,sep='_')]]<-model.matrix(tt,nd,contrasts.arg=fit$contrasts)}
calc<-function(w,data){b<-glm.fit(X,Y,weights=w/mean(w),family=quasibinomial());stopifnot(b$converged,b$rank==ncol(X),all(is.finite(b$coefficients)));v<-vapply(mats,function(m){pr<-plogis(m%*%b$coefficients);stopifnot(all(pr>=0&pr<=1));sum(w*pr)/sum(w)},0.0);dm<-unname(v['Men_1']-v['Men_0']);dw<-unname(v['Women_1']-v['Women_0']);c(v,Men_difference=dm,Women_difference=dw,Women_minus_men=dw-dm)}
stopifnot(all(vapply(mats,ncol,0L)==ncol(X)))

repall<-as.svrepdesign(ds,type='JKn',mse=TRUE);rep<-subset(repall,primary_domain)
r<-withReplicates(rep,calc,return.replicates=TRUE);est<-coef(r);se<-SE(r);df<-fit$df.residual;crit<-qt(.975,df)
res<-data.frame(estimand=names(est),estimate=as.numeric(est),se=as.numeric(se),ci_low=as.numeric(est-crit*se),ci_high=as.numeric(est+crit*se),df=df)
write.csv(res,file.path(out,'absolute_standardized_contrasts.csv'),row.names=FALSE)
ind<-vapply(mats,function(m)weighted.mean(plogis(m%*%coef(fit)),w),0.0);stopifnot(max(abs(ind-est[1:4]))<1e-8,all(is.finite(r$replicates)))
saveRDS(list(model=fit,replicate_results=r),file.path(local_out,'absolute_sensitivity_model.rds'))
writeLines(c(capture.output(sessionInfo()),paste('replicates',ncol(weights(rep,type='analysis'))),paste('full_model_rank',fit$rank),paste('survey_df',degf(p)),paste('residual_df',df),paste('probability_range',paste(range(fitted(fit)),collapse=' '))),file.path(local_out,'revision_analysis_checks.txt'))
print(tab[tab$group=='All',]);print(res)
