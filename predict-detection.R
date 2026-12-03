source("header.R")

options(mb.parallel = FALSE)

sbf_set_sub("detection")
locations <- sbf_load_object("locations")

loc <- "Cowichan Estuary"
for (loc in locations) {
  print(loc)
  
  sbf_set_sub("detection", loc)
  analysis <- sbf_load_object("analysis")
  data <- data_set(analysis)
  
  glance <- glance(analysis)
  coef <- coef(analysis, directional_information = FALSE, sd = FALSE) %>%
    mutate(across(estimate:svalue, \(x) signif(x, 3)))
  
  glance %>% print()
  coef %>% print(n = nrow(.)) 
  
  sbf_save_table(glance, caption = "Model convergence")
  sbf_save_table(coef, caption = "Model coefficients")
  
  # Survival probability
  survival <-
    predict(
      analysis, 
      new_data = xnew_data(data, years_between_visits = 1),
      term = "eSurvival", 
      sd = FALSE
    )
  
  gp <- ggplot(data = survival) +
    aes(x = location_name, y = estimate) +
    geom_pointrange(
      aes(ymin = lower, ymax = upper)
    ) +
    xlab("Rookery") +
    ylab("Annual Tag Persistence") +
    guides(x = guide_axis(angle = 45)) +
    NULL
  
  sbf_open_window(2, 2)
  sbf_print(gp)
  
  sbf_save_plot(
    x_name = "survival", 
    report = FALSE, 
    caption = str_c(
      "The predicted annual probability of tag persistence at",
      loc,
      "(with 95% CIs)"
    )
  )

  # Recapture probability - date
  recapture <- 
    xnew_data(data, xnew_seq(date, .length_out = nlevels(data$date) - 1)) %>% 
    predict(
      analysis, 
      new_data = .,
      term = "eRecapture", 
      sd = FALSE
    ) %>% 
    edit_stage_recap(var = "date")

  gp <- ggplot(data = recapture) +
    aes(x = date, y = estimate) +
    geom_pointrange(
      aes(ymin = lower, ymax = upper)
    ) +
    xlab("Date") +
    ylab("Recapture Probability") +
    facet_wrap(~location_name) +
    expand_limits(y = c(0, 1)) +
    guides(x = guide_axis(angle = 90)) +
    NULL
  
  sbf_open_window(6, 4)
  sbf_print(gp)
  
  sbf_save_plot(
    x_name = "recapture-date", 
    report = FALSE, 
    caption = str_c(
      "The predicted recapture probabilities by date at",
      loc,
      "(with 95% CIs)"
    )
  )
  
}

sbf_set_sub("detection")

# Recapture ----
recap_location <- 
  sbf_load_plots_data_recursive("recapture-date", include_root = FALSE) %>%
  unnest(plots_data) %>%
  mutate(
    location = factor(location_name),
    date = as.character(date),
    date = dtt_date(date),
    dayte = dtt_dayte(date),
    year = dtt_year(date)
  ) %>% 
  select(dayte, year, location_name, estimate, lower, upper, svalue)

gp <- ggplot(data = recap_location) +
  aes(x = dayte, y = estimate) +
  geom_pointrange(
    aes(
      ymin = lower, 
      ymax = upper, 
      colour = location_name, 
      shape = location_name,
      fill = location_name
    ),
    alpha = 0.6
  ) +
  xlab("Date") +
  ylab("Detection Probability") +
  scale_y_continuous(
    trans = "logit",
    breaks = c(0.001, 0.01, 0.1, 0.5, 0.9, 0.99, 0.999, 0.9999, 0.99999, 0.999999),
    labels = percent
  ) +
  scale_x_date(
    limits = function(x) c(
      as.Date(paste0(format(min(x), "%Y"), "-01-01")),
      as.Date(paste0(format(min(x), "%Y"), "-12-31"))
    ),
    date_breaks = "3 months",
    date_labels = "%b"
  ) +
  scale_shape_manual(values = c(21, 24, 22, 23)) +
  scale_colour_disc_poisson() + 
  scale_fill_disc_poisson() +
  facet_wrap(~year, nrow = 3) + 
  labs(colour = "Heron Rookery", fill = "Heron Rookery", shape = "Heron Rookery") + 
  NULL

sbf_open_window(7.17, 5)
sbf_print(gp)

sbf_save_plot(
  x_name = str_c("recap-location"), 
  report = TRUE, 
  caption = "The predicted detection probability (on the log-odds scale) by date and rookery (with 95% CIs)"
)

# Survival ----
surv_location <- 
  sbf_load_plots_data_recursive("^survival$", include_root = FALSE) %>%
  unnest(plots_data) %>%
  mutate(
    location = factor(location_name),
    date = as.character(date),
    date = dtt_date(date),
    date = factor(date)
  ) %>% 
  select(date, location_name, estimate, lower, upper, svalue)

gp <- ggplot(data = surv_location) +
  aes(x = location_name, y = estimate) +
  geom_pointrange(
    aes(ymin = lower, ymax = upper)
  ) +
  scale_y_continuous(
    trans = "logit",
    breaks = c(0.5, 0.9, 0.99, 0.999, 0.9999, 0.99999),
    labels = percent
  ) +
  xlab("Rookery") +
  ylab("Annual Tag Persistence") +
  expand_limits(y = c(0.5, 0.999)) +
  guides(x = guide_axis(angle = 45)) +
  NULL

sbf_open_window(3.48, 3.48)
sbf_print(gp)

sbf_save_plot(
  x_name = str_c("surv-location"), 
  report = TRUE, 
  caption = "The predicted annual probability of tag persistence (on the log-odds scale) by rookery (with 95% CIs)"
)
