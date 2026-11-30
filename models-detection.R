sbf_set_sub("detection")

description <- c(
  "`years_between_visits[t]`" = "The number of years between the `t`^th^ visit and the previous visit",
  "`capture_history[i, t]`" = "Whether or not the `i`^th^ individual tag was detected on the `t`^th^ visit",
  "`bAnnualSurvival`" = "The annual probability of tag persistence of PIT tags at the rookery",
  "`bRecapture`" = "Intercept for `logit(eRecapture[i, t])`",
  "`bRecaptureDate`" = "Effect of the `t`^th^ visit on `bRecapture`",
  "`bRecaptureIndividual`" = "Effect of the `i`^th^ individual tag on `bRecapture`",
  "`eRecapture[i, t]`" = "Expected detection probability of the `i`^th^ individual tag during the `t`^th^ visit",
  "`sRecaptureDate`" = "Standard deviation of the random effect of `bRecaptureDate` (for all rookeries except Nanaimo Estuary)",
  "`sRecaptureIndividual`" = "Standard deviation of the random effect of `bRecaptureIndividual`",
  "`bSkew`" = "Term controlling the skewness of the random effect of `bRecaptureIndividual` (Cowichan Estuary rookery only)",
  "`first[i]`" = "The first visit the `i`^th^ individual tag was detected at a rookery",
  "`last[i]`" = "The last visit the `i`^th^ individual tag was detected at a rookery",
  "`chi[i, t]`" = "Probability that the `i`^th^ individual is never captured again, if it is alive at time `t`",
  "`nindividual`" = "Number of individuals",
  "`ndate`" = "Number of scanning visits to the rookery",
  "`n_occ_minus_1`" = "Number of scanning visits to the rookery, less one",
  "`eSurvival[i, t]`" = "Expected survival probability of tags between the `t - 1`^th^ and `t`^th^ visit"
)

description <- tibble(
  Parameter = names(description),
  Description = description
)

description %<>% arrange(Parameter)

sbf_save_table(description, caption = "Parameter descriptions.")

model_nanaimo <- model(
  code = read_file("detection.stan"),
  new_expr = "
  for (i in 1:nObs) {
    logit(eRecapture[i]) <- bRecapture + bRecaptureDate[date[i]] + bRecaptureIndividual[individual[i]]
    eSurvival[i] <- bAnnualSurvival^years_between_visits[i]
  }",
  new_expr_vec = FALSE,
  modify_data = function(data) {
  
    d <- data[c("individual", "date", "detected", "years_between_visits")] %>% 
      as.data.frame()
    
    data$detected <- reshape2::acast(d, individual ~ date, value.var = "detected")
    capture_history <- data$detected
    capture_history[is.na(capture_history)] <- 0
    data$capture_history <- capture_history
    
    data$years_between_visits <- 
      d %>% 
      group_by(date) %>% 
      slice_head() %>% 
      mutate(years_between_visits = replace_na(years_between_visits, 0)) %>% 
      pull(years_between_visits)
      
    data
  },
  derived = c("log_lik", "lprior", "bRecaptureDate"),
  select_data = list(
    individual = factor(),
    date = factor(),
    detected = c(0, 1),
    years_between_visits = c(0, 8, NA),
    location_name = factor()
  ),
  random_effects = list(
    bRecaptureIndividual = "individual"
  )
)

sbf_save_block(rm_comments(template(model_nanaimo)), "template-nanaimo", caption = "Model description for the Nanaimo Estuary heron rookery.")

model_other <- update_model(
  model_nanaimo,
  code = read_file("detection-random.stan"),
  derived = c("log_lik", "lprior"),
  random_effects = list(
    bRecaptureDate = "date",
    bRecaptureIndividual = "individual"
  )
)

sbf_save_block(rm_comments(template(model_other)), "template-other", caption = "Model description for the Deep Bay and Victoria Beacon Hill Park heron rookeries.")

model_cowichan <- update_model(
  model_other,
  # has skew-normal random effect for bRecaptureIndividual
  code = read_file("detection-cowichan.stan") 
)

sbf_save_block(rm_comments(template(model_cowichan)), "template-cowichan", caption = "Model description for the Cowichan Estuary heron rookery.")