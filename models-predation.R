sbf_set_sub("predation")

description <- c(
  "`system[i]`" = "River system the `i`^th^ cohort was tagged in",
  "`species[i]`" = "The species of the `i`^th^ cohort",
  "`source[i]`" = "The tagging period of the `i`^th^ cohort",
  "`cohort_id[i]`" = "The ID of the `i`^th^ cohort",
  "`det_prob_beacon[i]`" = "Estimated detection probability at the Victoria Beacon Hill Park heron rookery for the `i`^th^ cohort",
  "`det_prob_cowichan[i]`" = "Estimated detection probability at the Cowichan Estuary heron rookery for the `i`^th^ cohort",
  "`det_prob_nanaimo[i]`" = "Estimated detection probability at the Nanaimo Estuary heron rookery for the `i`^th^ cohort",
  "`det_prob_deep_bay[i]`" = "Estimated detection probability at the Deep Bay heron rookery for the `i`^th^ cohort",
  "`detected[i, 1]`" = "The number of tags in the `i`^th^ cohort detected at the Victoria Beacon Hill Park heron rookery",
  "`detected[i, 2]`" = "The number of tags in the `i`^th^ cohort detected at the Cowichan Estuary heron rookery",
  "`detected[i, 3]`" = "The number of tags in the `i`^th^ cohort detected at the Nanaimo Estuary heron rookery",
  "`detected[i, 4]`" = "The number of tags in the `i`^th^ cohort detected at the Deep Bay heron rookery",
  "`detected[i, 5]`" = "The number of tags in the `i`^th^ cohort that were not detected at the four rookeries considered in this analysis",
  "`bOriginWild`" = "Effect of wild origin on `eOrigin`",
  "`bOriginHatchery`" = "Effect of hatchery origin on `eOrigin`",
  "`bPropHatchery`" = "The expected proportion of fish in a cohort that are of hatchery origin",
  "`eOrigin[i]`" = "Intercept for `ePredation`",
  "`eHatchery[i]`" = "Expected proportion of a cohort that is of hatchery origin",
  "`ePredation[i]`" = "Expected heron predation rate on the `i`^th^ cohort, on the log-odds scale, without the effect of distance",
  "`bSource`" = "Effect of `source` on `ePredation`",
  "`bSourceParams[1]`" = "Effect of being tagged in the `estuary` period compared to the `river` period",
  "`bSourceParams[2]`" = "Effect of being tagged in the `early marine` period compared to the `river` period",
  "`bCohortID`" = "Effect of `cohort_id[i]` on `ePredation`",
  "`sCohortID`" = "SD of the random effect of `bCohortID`",
  "`ePredationBeacon[i]`" = "Expected predation rate on the `i`^th^ cohort at the Victoria Beacon Hill Park rookery",
  "`ePredationCowichan[i]`" = "Expected predation rate on the `i`^th^ cohort at the Cowichan Estuary rookery",
  "`ePredationNanaimo[i]`" = "Expected predation rate on the `i`^th^ cohort at the Nanaimo Estuary rookery",
  "`ePredationDeepBay[i]`" = "Expected predation rate on the `i`^th^ cohort at the Deep Bay rookery",
  "`bSystemBeacon`" = "Effect of `system` on `logit(ePredationBeacon)`",
  "`bSystemCowichan`" = "Effect of `system` on `logit(ePredationCowichan)`",
  "`bSystemNanaimo`" = "Effect of `system` on `logit(ePredationNanaimo)`",
  "`bSystemDeepBay`" = "Effect of `system` on `logit(ePredationDeepBay)`",
  "`eScanned[i, 1]`" = "Expected probability of the `i`^th^ cohort being scanned at the Victoria Beacon Hill Park rookery",
  "`eScanned[i, 2]`" = "Expected probability of the `i`^th^ cohort being scanned at the Cowichan Estuary rookery",
  "`eScanned[i, 3]`" = "Expected probability of the `i`^th^ cohort being scanned at the Nanaimo Estuary rookery",
  "`eScanned[i, 4]`" = "Expected probability of the `i`^th^ cohort being scanned at the Deep Bay rookery",
  "`eScanned[i, 5]`" = "Expected probability of not being detected at any of the four rookeries considered in this analysis",
  "`hatchery[i]`" = "Proportion of the `i`^th^ cohort that is of hatchery origin",
  "`hatchery_disc[i]`" = "Proportion of cohort of hatchery origin for cohorts that are entirely hatchery (1) or entirely wild (0)",
  "`continuous_index[i]`" = "Indexes of `hatchery` that are between 0 and 1 or are unknown",
  "`discrete_index[i]`" = "Indexes of `hatchery` that are either 0 or 1",
  "`hatchery_cont_obs_bol[i]`" = "Logical variable describing whether or not the `i`^th^ cohort has a `hatchery` value between 0 and 1",
  "`nObs`" = "Number of observations",
  "`nsource`" = "Number of tagging periods",
  "`nannual`" = "Number of outmigration years",
  "`annual[i]`" = "Outmigration year of the `i`^th^ cohort",
  "`nspecies`" = "Number of species",
  "`ncohort_id`" = "Number of cohorts",
  "`nsystem`" = "Number of systems",
  "`cohort_size_cont[i]`" = "Number of individuals in the `i`^th^ cohort with a proportion of hatchery fish between 0 and 1 or with missing hatchery information",
  "`nhatchery_cont`" = "Number of cohorts with a proportion of hatchery fish between 0 and 1 or with missing hatchery information",
  "`nhatchery_disc`" = "Number of cohorts with a known proportion of hatchery fish that are either 0 or 1",
  "`nhatchery_cont_obs`" = "Number of cohorts with a known proportion of hatchery fish between 0 and 1",
  "`nhatchery_cont_mis`" = "Number of cohorts with an unknown proportion of hatchery fish between 0 and 1",
  "`hatchery_cont_index`" = "Indexes for imputing the missing values in `hatchery`",
  "`ii_obs`" = "Indexes to combine the observed `hatchery` values between 0 and 1",
  "`ii_mis`" = "Indexes to combine the missing `hatchery` values between 0 and 1",
  "`hatchery_cont_obs`" = "Observed `hatchery` values between 0 and 1",
  "`doy[i]`" = "Day of year the `i`^th^ cohort was released",
  "`eHatchery_cont_mis[i]`" = "Expected proportion of hatchery fish for the `i`^th^ cohort missing hatchery information",
  "`bDoy`" = "Effect of `doy` on `ePredation` using a seasonal cosine wave with period of 1 year",
  "`bPhase`" = "Phase shift of seasonal cosine wave describing day of year effect on `ePredation`",
  "`bDeposition`" = "Probability that tags eaten by heron are excreted at a rookery",
  "`sAnnual`" = "SD of the random effect of `bAnnual`",
  "`bAnnual`" = "Effect of `annual` on `ePredation`",
  "`sSpecies`" = "SD of the random effect of `bSpecies`",
  "`bSpecies`" = "Effect of `species` on `ePredation`",
  "`sSystemRookery`" = "SD of the random effects of `bSystemBeacon`, `bSystemCowichan`, `bSystemNanaimo`, and `bSystemDeepBay`",
  "`hatchery_cont`" = "Combined observed and expected values of `hatchery` between 0 and 1",
  "`eAlpha[i]`" = "First parameter of the beta distribution describing hatchery values between 0 and 1",
  "`eBeta[i]`" = "Second parameter of the beta distribution describing hatchery values between 0 and 1",
  "`bDistance`" = "Effect of distance between system mouth and heron rookery on the predation rate",
  "`distance_beacon[i]`" = "Standardized distance between the Victoria Beacon Hill Park heron rookery and mouth of the system the `i`^th^ cohort was tagged in",
  "`distance_cowichan[i]`" = "Standardized distance between the Cowichan Estuary heron rookery and mouth of the system the `i`^th^ cohort was tagged in",
  "`distance_nanaimo[i]`" = "Standardized distance between the Nanaimo Estuary heron rookery and mouth of the system the `i`^th^ cohort was tagged in",
  "`distance_deep_bay[i]`" = "Standardized distance between the Deep Bay heron rookery and mouth of the system the `i`^th^ cohort was tagged in"
)

description <- tibble(
  Parameter = names(description),
  Description = description
)

description %<>% arrange(Parameter)

sbf_save_table(description, caption = "Parameter descriptions.")

model <- model(
  code = read_file("predation.stan"),
  new_expr = "
  for(i in 1:nObs) {
    eHatchery[i] <- if_else2(!is.na(hatchery[i]), hatchery[i], bPropHatchery)
    eOrigin[i] <- bOriginWild * (1 - eHatchery[i]) + bOriginHatchery * eHatchery[i]
    eDoy[i] <- bDoy * cos((doy[i] / 365.25 + bPhase - 0.75) * 6.283186)
    eSystem[i] <- case_when(
      location_name == 1 ~ bSystemBeacon[system[i]],
      location_name == 2 ~ bSystemCowichan[system[i]],
      location_name == 3 ~ bSystemNanaimo[system[i]],
      location_name == 4 ~ bSystemDeepBay[system[i]],
      TRUE ~ NA
    )
    logit(ePredation[i]) <- eOrigin[i] + eDoy[i] + eSystem[i] + bSource[source[i]] + bAnnual[annual[i]] + bCohortID[cohort_id[i]] + bDistance * distance[i] + bSpecies[species[i]]
    prediction[i] <- ePredation[i]
    eScanned[i] <- ePredation[i] * bDeposition * det_prob[i]
  }
  # Not detected rows (location_name 5) are only added by residuals-predation.R
  if (any(location_name == 5)) {
    eScannedRookeries <- rowsum(if_else2(location_name == 5, 0, eScanned), cohort_id)[as.character(cohort_id), 1]
    eScanned <- if_else2(location_name == 5, 1 - eScannedRookeries, eScanned)
    residual <- res_multinom(detected, cohort_size, eScanned, group = cohort_id)
  }
  fit <- cohort_size * eScanned",
  new_expr_vec = TRUE,
  modify_data = function(data) {

    d <- data[c("cohort_id", "cohort_size", "detected", "distance", 
                "location_name", "det_prob")] %>% 
      as.data.frame() %>% 
      mutate(
        location_name = locations[location_name],
        location_name = str_replace(location_name, "Victoria Beacon Hill Park", "beacon"),
        location_name = str_replace(location_name, "Cowichan Estuary", "cowichan"),
        location_name = str_replace(location_name, "Nanaimo Estuary", "nanaimo"),
        location_name = str_replace(location_name, "Deep Bay", "deep_bay"),
      ) %>% 
      pivot_wider(
        id_cols = c("cohort_size", "cohort_id"),
        names_from = location_name,
        values_from = c(detected, distance, det_prob)
      )
    
    data$distance_beacon <- d$distance_beacon
    data$distance_cowichan <- d$distance_cowichan
    data$distance_nanaimo <- d$distance_nanaimo
    data$distance_deep_bay <- d$distance_deep_bay
    
    data$det_prob_beacon <- d$det_prob_beacon
    data$det_prob_cowichan <- d$det_prob_cowichan
    data$det_prob_nanaimo <- d$det_prob_nanaimo
    data$det_prob_deep_bay <- d$det_prob_deep_bay
    
    d %<>% 
      mutate(never_detected = cohort_size - detected_beacon - detected_cowichan - detected_nanaimo - detected_deep_bay) %>% 
      select(detected_beacon, detected_cowichan, detected_nanaimo, detected_deep_bay, never_detected)
    
    data$detected <- as.matrix(d)
    
    dat <- data[c("system", "doy", "annual", "species", "source", "cohort_id", "cohort_size", "hatchery")] %>% 
      as.data.frame() %>% 
      group_by(cohort_id) %>% 
      slice_head()
    
    data$system <- dat$system
    data$doy <- dat$doy
    data$annual <- dat$annual
    data$species <- dat$species
    data$cohort_id <- dat$cohort_id
    data$cohort_size <- dat$cohort_size
    data$hatchery <- dat$hatchery
    data$source <- dat$source
    
    data$nObs <- nrow(dat)
    
    data$discrete <- if_else2(data$hatchery == 0 | data$hatchery == 1, TRUE, FALSE)
    data$hatchery_disc <- data$hatchery[data$discrete]
    data$nhatchery_disc <- length(data$hatchery_disc)
    data$discrete_index <- which(data$discrete)
    # continuous includes the NAs
    data$continuous <- if_else2((data$hatchery != 0 & data$hatchery != 1) | is.na(data$hatchery), TRUE, FALSE)
    data$hatchery_cont <- data$hatchery[data$continuous]
    data$nhatchery_cont <- length(data$hatchery_cont)
    data$continuous_index <- which(data$continuous)
    data$cohort_size_cont <- data$cohort_size[data$continuous]

    data$hatchery <- NULL
    
    # Extra variables needed for Stan hatchery imputation
    data$hatchery_cont_obs_bol <- !is.na(data$hatchery_cont)
    data$ii_obs <- which(!is.na(data$hatchery_cont))
    data$hatchery_cont_obs <- data$hatchery_cont[data$ii_obs]
    data$nhatchery_cont_obs <- length(data$ii_obs)
    data$ii_mis <- which(is.na(data$hatchery_cont))
    data$nhatchery_cont_mis <- length(data$ii_mis)
    
    data$hatchery_cont_index[data$ii_obs] <- 1:data$nhatchery_cont_obs
    data$hatchery_cont_index[data$ii_mis] <- 1:data$nhatchery_cont_mis
    data$hatchery_cont <- NULL
    
    data
  },
  select_data = list(
    detected = c(0L, 2e5L),
    cohort_size = c(1L, 2e5L),
    system = factor(),
    annual = factor(),
    doy = c(1L, 366L),
    species = factor(),
    source = factor(),
    hatchery = c(0, 1, NA),
    cohort_id = factor(),
    location_name = factor(),
    det_prob = c(0, 1, NA),
    `distance*` = c(0, 600, NA)
  ),
  derived = c("bSource", "log_lik", "lprior"),
  random_effects = list(
    bAnnual = "annual",
    bCohortID = "cohort_id",
    bSystemBeacon = "system",
    bSystemCowichan = "system",
    bSystemNanaimo = "system",
    bSystemDeepBay = "system",
    bSpecies = "species"
  )
)

sbf_save_block(template(model), "template", caption = "Model description.")
