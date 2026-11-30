data {
  int<lower=0> nObs;
  int<lower=0> nannual;
  int<lower=0> nsource;
  int<lower=0> nspecies;
  int<lower=0> ncohort_id;
  int<lower=0> nhatchery_disc;
  int<lower=0> nhatchery_cont;
  int<lower=0> nsystem;
  array[nhatchery_disc] int<lower=0> hatchery_disc;
  array[nhatchery_cont] int<lower=0> continuous_index;
  array[nhatchery_disc] int<lower=0> discrete_index;
  array[nhatchery_cont] int<lower=0> cohort_size_cont;
  array[nhatchery_cont] int<lower=0> hatchery_cont_obs_bol;
  int<lower=0> nhatchery_cont_obs;
  int<lower=0> nhatchery_cont_mis;
  array[nhatchery_cont] int<lower=0> hatchery_cont_index;
  array[nhatchery_cont_obs] int<lower=1, upper=nhatchery_cont_obs + nhatchery_cont_mis> ii_obs;
  array[nhatchery_cont_mis] int<lower=1, upper=nhatchery_cont_obs + nhatchery_cont_mis> ii_mis;
  array[nhatchery_cont_obs] real<lower=0, upper=1> hatchery_cont_obs;
  array[nObs] real<lower=1, upper=366> doy;
  array[nObs] int<lower=1> annual;
  array[nObs] int<lower=1> source;
  array[nObs] int<lower=1> cohort_id;
  array[nObs] int<lower=1> system;
  array[nObs] int<lower=1> species;
  array[nObs] real distance_beacon;
  array[nObs] real distance_cowichan;
  array[nObs] real distance_nanaimo;
  array[nObs] real distance_deep_bay;
  array[nObs, 5] int<lower=0> detected;
  array[nObs] real<lower=0, upper=1> det_prob_beacon;
  array[nObs] real<lower=0, upper=1> det_prob_cowichan;
  array[nObs] real<lower=0, upper=1> det_prob_nanaimo;
  array[nObs] real<lower=0, upper=1> det_prob_deep_bay;
}

parameters {
  real<lower=0, upper=1> bPropHatchery;
  array[nhatchery_cont_mis] real<lower=0, upper=1> eHatchery_cont_mis;
  real bOriginWild;
  real bOriginHatchery;
  real<lower=0> bDoy;
  real<lower=0, upper=1> bPhase;
  real<lower=0, upper=1> bDeposition;
  real<lower=0> sAnnual;
  array[nannual] real bAnnual;
  vector[nsource - 1] bSourceParams;
  real<lower=0> sCohortID;
  array[ncohort_id] real bCohortID;
  real<lower=0> sSystemRookery;
  array[nsystem] real bSystemBeacon;
  array[nsystem] real bSystemCowichan;
  array[nsystem] real bSystemNanaimo;
  array[nsystem] real bSystemDeepBay;
  real bDistance;
  real<lower=0> sSpecies;
  array[nspecies] real bSpecies;
}

transformed parameters {
  array[nhatchery_cont] real hatchery_cont;
  hatchery_cont[ii_obs] = hatchery_cont_obs;
  hatchery_cont[ii_mis] = eHatchery_cont_mis;
  vector[nsource] bSource;
  
  array[nhatchery_cont] real eAlpha;
  array[nhatchery_cont] real eBeta;
  array[nObs] real eHatchery;
  
  array[nObs] real ePredation;
  array[nObs] real ePredationBeacon;
  array[nObs] real ePredationCowichan;
  array[nObs] real ePredationNanaimo;
  array[nObs] real ePredationDeepBay;
  array[nObs] real eDoy;
  array[nObs] real eOrigin;
  array[nObs] simplex[5] eScanned;
  
  bSource[1] = 0;
  for (i in 1:(nsource - 1)) {
    bSource[i + 1] = bSourceParams[i];
  }
  
  for (i in 1:nhatchery_disc) {
    eHatchery[discrete_index[i]] = hatchery_disc[i];
  }
  
  for (i in 1:nhatchery_cont) {
    eAlpha[i] = bPropHatchery * cohort_size_cont[i];
    eBeta[i] = (1 - bPropHatchery) * cohort_size_cont[i];
    eHatchery[continuous_index[i]] = hatchery_cont[i];
  }
  
  for (i in 1:nObs) {
    eOrigin[i] = bOriginWild * (1 - eHatchery[i]) + bOriginHatchery * eHatchery[i];
    eDoy[i] = bDoy * cos((doy[i] / 365.25 + bPhase - 0.75) * 6.283186);
    ePredation[i] = eOrigin[i] + eDoy[i] + bSource[source[i]] + bAnnual[annual[i]] + bCohortID[cohort_id[i]] + bSpecies[species[i]];
    ePredationBeacon[i] = inv_logit(ePredation[i] + bDistance * distance_beacon[i] + bSystemBeacon[system[i]]);
    ePredationCowichan[i] = inv_logit(ePredation[i] + bDistance * distance_cowichan[i] + bSystemCowichan[system[i]]);
    ePredationNanaimo[i] = inv_logit(ePredation[i] + bDistance * distance_nanaimo[i] + bSystemNanaimo[system[i]]);
    ePredationDeepBay[i] = inv_logit(ePredation[i] + bDistance * distance_deep_bay[i] + bSystemDeepBay[system[i]]);
    eScanned[i, 1] = ePredationBeacon[i] * bDeposition * det_prob_beacon[i];
    eScanned[i, 2] = ePredationCowichan[i] * bDeposition * det_prob_cowichan[i];
    eScanned[i, 3] = ePredationNanaimo[i] * bDeposition * det_prob_nanaimo[i];
    eScanned[i, 4] = ePredationDeepBay[i] * bDeposition * det_prob_deep_bay[i];
    eScanned[i, 5] = 1 - eScanned[i, 1] - eScanned[i, 2] - eScanned[i, 3] - eScanned[i, 4];
  }
}

model {
  bPropHatchery ~ beta(1, 1);
  bOriginWild ~ normal(-12, 4);
  bOriginHatchery ~ normal(-12, 4);
  bDoy ~ exponential(1);
  bPhase ~ beta(1, 1);
  bSourceParams ~ normal(0, 2);
  sAnnual ~ exponential(1);
  bAnnual ~ normal(0, sAnnual);
  sCohortID ~ exponential(1);
  bCohortID ~ normal(0, sCohortID);
  sSystemRookery ~ exponential(0.2);
  bSystemBeacon ~ normal(0, sSystemRookery); 
  bSystemCowichan ~ normal(0, sSystemRookery);
  bSystemNanaimo ~ normal(0, sSystemRookery);
  bSystemDeepBay ~ normal(0, sSystemRookery);
  bDeposition ~ beta(13, 13);
  bDistance ~ normal(-4, 4);
  sSpecies ~ exponential(0.5);
  bSpecies ~ normal(0, sSpecies);

  for (i in 1:nhatchery_cont) {
    if (hatchery_cont_obs_bol[i]) {
      hatchery_cont_obs[hatchery_cont_index[i]] ~ beta(eAlpha[i], eBeta[i]);
    } else {
      eHatchery_cont_mis[hatchery_cont_index[i]] ~ beta(eAlpha[i], eBeta[i]);
    }
  }

  for (i in 1:nhatchery_disc) {
    hatchery_disc[i] ~ bernoulli(bPropHatchery);
  }
  
  for (i in 1:nObs) {
    detected[i, ] ~ multinomial(to_vector(eScanned[i, ]));
  }
}

generated quantities {
  array[nObs] real log_lik;
  real lprior;

  for (i in 1:nObs) {
    log_lik[i] = multinomial_lpmf(detected[i, ] | to_vector(eScanned[i, ]));
  }

  for (j in 1:nhatchery_cont) {
    int i = continuous_index[j];
    if (hatchery_cont_obs_bol[j]) {
      log_lik[i] +=
        beta_lpdf(hatchery_cont_obs[hatchery_cont_index[j]] |
                  eAlpha[j], eBeta[j]);
    } else {
      log_lik[i] +=
        beta_lpdf(eHatchery_cont_mis[hatchery_cont_index[j]] |
                  eAlpha[j], eBeta[j]);
    }
  }

  for (j in 1:nhatchery_disc) {
    int i = discrete_index[j];
    log_lik[i] +=
      bernoulli_lpmf(hatchery_disc[j] | bPropHatchery);
  }

  lprior = beta_lpdf(bPropHatchery | 1, 1) +
           normal_lpdf(bOriginWild | -12, 4) +
           normal_lpdf(bOriginHatchery | -12, 4) +
           exponential_lpdf(bDoy | 1) +
           beta_lpdf(bPhase | 1, 1) +
           normal_lpdf(bSourceParams | 0, 2) +
           exponential_lpdf(sAnnual | 1) +
           exponential_lpdf(sCohortID | 1) +
           exponential_lpdf(sSystemRookery | 0.2) +
           beta_lpdf(bDeposition | 13, 13) +
           normal_lpdf(bDistance | -4, 4) +
           exponential_lpdf(sSpecies | 0.5);
}
