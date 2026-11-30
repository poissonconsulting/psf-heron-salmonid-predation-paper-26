source("header.R")

options(mb.parallel = FALSE)

sbf_set_sub("detection")
locations <- sbf_load_object("locations")

detection_probs <- list()

loc <- "Cowichan Estuary"
for (loc in locations) {

  sbf_set_sub("detection", loc)
  analysis <- sbf_load_object("analysis")
  data <- data_set(analysis)

  analysis$model <- update_model(
    analysis$model,
    new_expr = "
    for (i in 1:nObs) {
      logit(eRecapture[i]) <- bRecapture + bRecaptureDate[date[i]] + 
          bRecaptureIndividual[individual[i]]
      eSurvival[i] <- bAnnualSurvival^years_between_visits[i]
      prediction[i] <- 1 - (eRecapture[i] * eSurvival[i])
    }",
    select_data = list(
      individual = factor(),
      date = factor(),
      detected = c(0, 1),
      years_between_visits = c(0, 25, NA),
      location_name = factor()
    )
  )

  # Probability of detection is p(survival) * p(recapture) for each visit
  # Calculate for every scanning visit after tagging cohort dates
  # with actual estimated probabilites
  predation <- sbf_load_data("data", sub = "predation")

  # Release dates
  release_dates <-
    predation %>% 
    distinct(release_date) %>% 
    arrange(release_date)

  # Rookery
  scan_dates <- 
    data %>% 
    distinct(date) %>%
    mutate(date = as.Date(date)) %>% 
    rename(scan_date = date) %>% 
    arrange(scan_date)

  last_scan_date <- max(scan_dates$scan_date)

  new_dat <- xnew_data(data) %>% select(detected, individual)

  visit_data <- 
    data %>% 
    distinct(location_name, date) %>%
    cross_join(new_dat)

  preds <- 
    release_dates %>% 
    filter(release_date < last_scan_date) %>% 
    left_join(
      scan_dates, join_by(release_date < scan_date)
    ) %>% 
    rename(date = scan_date) %>% 
    mutate(
      date = factor(date, levels = levels(visit_data$date)),
      weeks_between_visits = difftime(date, release_date, units = "weeks"),
      years_between_visits = as.numeric(weeks_between_visits) / 52
    ) %>% 
    left_join(visit_data, join_by(date))

  preds_date <-
    preds %>% 
    mcmc_derive_data(analysis, new_data = .) %>% 
    group_by(release_date) %>% 
    summarize(.fun = \(x) prod(x, na.rm = TRUE))

  preds_last_scan <- 
    preds %>% 
    filter(date == as.character(last_scan_date)) %>% 
    select(-date) %>% 
    cross_join(xnew_data(data) %>% select(date)) %>% 
    mcmc_derive_data(analysis, new_data = .)

  preds_location <- 
    combine_samples(
      preds_last_scan,
      preds_date,
      fun = \(x) prod(x, na.rm = TRUE),
      join_by(release_date)
    ) %>% 
    group_by(release_date) %>% 
    summarise(.fun = \(x) 1 - x)

  loc_short <- case_when(
    loc == "Cowichan Estuary" ~ "cowichan",
    loc == "Nanaimo Estuary" ~ "nanaimo",
    loc == "Victoria Beacon Hill Park" ~ "beacon",
    loc == "Deep Bay" ~ "deep_bay"
  )

  loc_short <- str_c(loc_short, "_det_prob")

  detection_probs[[which(locations == loc)]] <-
    tibble(
      release_date = preds_location$data$release_date,
      loc_short = loc_short,
      det_prob = estimates(preds_location$mcmc, fun = median)
    )

}

detection_probs %<>% 
  list_rbind() %>% 
  pivot_wider(
    names_from = loc_short,
    values_from = det_prob
  )

sbf_set_sub("predation")
sbf_save_data(detection_probs)

if (FALSE) {
  sbf_compare_data_archive()
}
