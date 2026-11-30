
functions {
  int first_capture(array[] int y_i) {
    for (k in 1 : size(y_i)) {
      if (y_i[k]) {
        return k;
      }
    }
    return 0;
  }
  int last_capture(array[] int y_i) {
    for (k_rev in 0 : (size(y_i) - 1)) {
      int k = size(y_i) - k_rev;
      if (y_i[k]) {
        return k;
      }
    }
    return 0;
  }
  matrix prob_uncaptured(int nindividual, int ndate, matrix eRecapture, matrix eSurvival) {
    matrix[nindividual, ndate] chi;
    for (i in 1 : nindividual) {
      chi[i, ndate] = 1.0;
      for (t in 1 : (ndate - 1)) {
        int t_curr = ndate - t;
        int t_next = t_curr + 1;
        t_curr = ndate - t;
        t_next = t_curr + 1;
        chi[i, t_curr] = (1 - eSurvival[i, t_curr])
                         + eSurvival[i, t_curr] * (1 - eRecapture[i, t_next - 1])
                           * chi[i, t_next];
      }
    }
    return chi;
  }
}

data {
  int<lower=0> nindividual; 
  int<lower=2> ndate; 
  array[ndate] real<lower=0> years_between_visits;
  array[nindividual, ndate] int<lower=0, upper=1> capture_history; 
}

transformed data {
  int n_occ_minus_1 = ndate - 1;
  array[nindividual] int<lower=0, upper=ndate> first;
  array[nindividual] int<lower=0, upper=ndate> last;
  
  for (i in 1 : nindividual) {
    first[i] = first_capture(capture_history[i]);
  }
  for (i in 1 : nindividual) {
    last[i] = last_capture(capture_history[i]);
  }
}

parameters {
  real<lower=0, upper=1> bAnnualSurvival; 
  real bRecapture; 
  vector[n_occ_minus_1] bRecaptureDate;
  real<lower=0> sRecaptureDate;
  vector[nindividual] bRecaptureIndividual;
  real<lower=0> sRecaptureIndividual;
  real bSkew;
}

transformed parameters {
  matrix<lower=0, upper=1>[nindividual, n_occ_minus_1] eSurvival;
  matrix<lower=0, upper=1>[nindividual, n_occ_minus_1] eRecapture;
  matrix<lower=0, upper=1>[nindividual, ndate] chi;
  
  for (i in 1:nindividual) {
    for (t in 1:(first[i] - 1)) {
      eSurvival[i, t] = 0;
      eRecapture[i, t] = 0;
    }
    for (t in first[i]:n_occ_minus_1) {
      eSurvival[i, t] = bAnnualSurvival^years_between_visits[t];
      eRecapture[i, t] = inv_logit(bRecapture + bRecaptureDate[t] + bRecaptureIndividual[i]);
    }
  }
  chi = prob_uncaptured(nindividual, ndate, eRecapture, eSurvival);

}

model {
  bAnnualSurvival ~ beta(1, 1);
  bRecapture ~ normal(0, 5);
  sRecaptureDate ~ exponential(0.1);
  bRecaptureDate ~ normal(0, sRecaptureDate);
  sRecaptureIndividual ~ exponential(0.1);

  bSkew ~ normal(0, 10);

  real delta = bSkew / sqrt(1 + square(bSkew));
  real skew_mean = -sRecaptureIndividual * delta * sqrt(2 / pi());
  bRecaptureIndividual ~ skew_normal(skew_mean, sRecaptureIndividual, bSkew);
  
  for (i in 1:nindividual) {
    if (first[i] > 0) {
      for (t in (first[i] + 1):last[i]) {
        1 ~ bernoulli(eSurvival[i, t - 1]);
        capture_history[i, t] ~ bernoulli(eRecapture[i, t - 1]);
      }
      1 ~ bernoulli(chi[i, last[i]]);
    }
  }
}

generated quantities {
  array[nindividual] real log_lik;
  real lprior;

  for (i in 1:nindividual) {
    log_lik[i] = 0;
    if (first[i] > 0) {
      for (t in (first[i] + 1) : last[i]) {
        log_lik[i] += bernoulli_lpmf(1 | eSurvival[i, t - 1]);
        log_lik[i] += bernoulli_lpmf(capture_history[i, t] | eRecapture[i, t - 1]);
      }
      log_lik[i] += bernoulli_lpmf(1 | chi[i, last[i]]);
    }
  }

  lprior = beta_lpdf(bAnnualSurvival | 1, 1) +
           normal_lpdf(bRecapture | 0, 5) + 
           exponential_lpdf(sRecaptureDate | 0.1) +
           exponential_lpdf(sRecaptureIndividual | 0.1) +
           normal_lpdf(bSkew| 0, 10);

}
