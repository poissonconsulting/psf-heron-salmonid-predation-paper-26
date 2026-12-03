source("header.R")

options(mb.parallel = FALSE)

sbf_set_sub("predation")

analysis <- sbf_load_object("analysis")
data <- data_set(analysis)

glance <- glance(analysis)
coef <- coef(analysis, directional_information = FALSE, sd = FALSE) %>%
  mutate(across(estimate:svalue, \(x) signif(x, 3)))

glance %>% print()
coef %>% print(n = nrow(.)) 

sbf_save_table(glance, caption = "Model convergence")
sbf_save_table(coef, caption = "Model coefficients")

# Origin ----
origin <- 
  xnew_data(data, xcast(hatchery = c(0, 1), distance = dist_val)) %>% 
  predict(analysis, ., sd = FALSE) %>% 
  mutate(origin = factor(hatchery, labels = c("wild", "hatchery")))

gp <- ggplot(data = origin) +
  aes(x = fct_relabel(origin, str_to_title), y = estimate) +
  geom_pointrange(aes(ymin = lower, ymax = upper)) +
  scale_y_predation() +
  expand_limits(y = 0) +
  xlab("Origin") +
  NULL

sbf_open_window(3.48, 3)
sbf_print(gp)

sbf_save_plot(
  x_name = "pred_origin", 
  report = TRUE, 
  caption = glue("Predation rate {pred_rate_units} by cohort origin, for river-released fish for a rookery {dist_val} km from a system mouth (with 95% CIs)")
)

# Period
source <- predict(analysis, xnew_data(data, source, xcast(distance = dist_val)), sd = FALSE) 

gp <- ggplot(data = source) + 
  aes(x = fct_relabel(source, str_to_title), y = estimate) +
  geom_pointrange(aes(ymin = lower, ymax = upper)) +
  scale_y_predation() +
  xlab("Tagging Period") +
  expand_limits(y = 0) +
  NULL

sbf_open_window(3.48, 3)
sbf_print(gp)

sbf_save_plot(
  x_name = "pred_source", 
  report = TRUE, 
  caption = glue("Predation rate {pred_rate_units} for a rookery {dist_val} km from a system mouth by tagging period (with 95% CIs)")
)

# Day of year 
doy <- predict(analysis, new_data = xnew_data(data, doy = 1:365, xcast(distance = dist_val)), sd = FALSE) %>% 
  mutate(date = dtt_doy_to_date(doy)) %>% 
  filter(dtt_month(date) %in% 4:7)

gp <- ggplot(doy) + 
  aes(x = date, y = estimate, group = cohort_id) +
  geom_line() +
  geom_line(aes(y = lower), linetype = "dotted") +
  geom_line(aes(y = upper), linetype = "dotted") +
  scale_y_predation() +
  scale_x_date(date_labels = "%b") +
  xlab("Release Day of Year") +
  NULL

sbf_open_window(3.48, 3)
sbf_print(gp)

sbf_save_plot(
  x_name = "pred_doy", 
  report = TRUE, 
  caption = glue("Predation rate {pred_rate_units} by tagging day of year for river-released cohorts for a rookery {dist_val} km from a system mouth (with 95% CIs). Predictions outside of April to July are not shown because there are very few cohorts released outside of that window.")
)

# Annual
annual <- predict(analysis, xnew_data(data, annual, xcast(distance = dist_val)), sd = FALSE)

gp <- ggplot(annual) +
  geom_pointrange(aes(x = annual, y = estimate, ymin = lower, ymax = upper)) +
  scale_y_predation() +
  xlab("Tagging Year") +
  guides(x = guide_axis(angle = 45)) +
  NULL

sbf_open_window(3.48, 2.6)
sbf_print(gp)

sbf_save_plot(
  x_name = "pred_annual", 
  report = TRUE, 
  caption = glue("Predation rate {pred_rate_units} for a rookery {dist_val} km from a system mouth by tagging year for river-released cohorts (with 95% CIs)")
)

# species
species <- predict(
  analysis, 
  new_data = xnew_data(data, species, xcast(distance = dist_val)), 
  sd = FALSE
)

gp <- ggplot(species) +
  geom_pointrange(aes(x = species, y = estimate, ymin = lower, ymax = upper)) +
  scale_x_discrete(labels = str_to_title) +
  scale_y_predation() +
  xlab("Species") +
  guides(x = guide_axis(angle = 45)) +
  NULL

sbf_open_window(3.48, 3.5)
sbf_print(gp)

sbf_save_plot(
  x_name = "pred_species", 
  report = TRUE, 
  caption = glue("Predation rate {pred_rate_units} for a rookery {dist_val} km from a system mouth by species for river-released cohorts (with 95% CIs)")
)

# Distance
distance <- predict(
  analysis, 
  new_data = xnew_data(data, distance = seq(0, 100, length.out = 50)), 
  sd = FALSE
)

gp <- ggplot(distance) +
  geom_line(aes(x = distance, y = estimate)) +
  geom_line(aes(x = distance, y = lower), linetype = "dotted") +
  geom_line(aes(x = distance, y = upper), linetype = "dotted") +
  scale_y_predation() +
  xlab("Distance (km)") +
  NULL

sbf_open_window(3.48, 3)
sbf_print(gp)

sbf_save_plot(
  x_name = "pred_distance",
  report = TRUE,
  caption = glue("Predation rate {pred_rate_units} by distance between tagging system mouth and rookery for river-released cohorts (with 95% CIs)")
)

# System
new_dat <- xnew_data(data)
distances <- sbf_load_data("distances") %>% 
  mutate(
    system = factor(system, levels = levels(new_dat$system)),
    location_name = factor(location_name, levels = levels(new_dat$location_name))
  )

system_distances <- cross_join(
  xnew_data(data) %>% select(-system, -location_name, -distance),
  distances
)

system <- predict(analysis, new_data = system_distances, sd = FALSE)

gp <- ggplot(system) +
  geom_pointrange(
    aes(
      x = distance,
      y = estimate,
      ymin = lower,
      ymax = upper,
      colour = location_name,
      shape = location_name,
      fill = location_name
    ),
    alpha = 0.6
  ) +
  facet_wrap(~system, labeller = labeller(.default = str_to_title)) +
  scale_y_predation(
    transform = "log10"
  ) +
  scale_colour_disc_poisson() +
  scale_shape_manual(values = c(21, 24, 22, 23)) +
  scale_fill_disc_poisson() +
  xlab("Distance (km)") +
  labs(colour = "Rookery:", shape = "Rookery:", fill = "Rookery:") +
  guides(x = guide_axis(angle = 45)) +
  theme(legend.position = "bottom") +
  NULL

sbf_open_window(7.17, 5.5)
sbf_print(gp)

sbf_save_plot(
  x_name = "pred_rookery_system",
  report = TRUE,
  caption = glue("Predation rate {pred_rate_units}, on the log scale, by distance between rookery and system mouth, system, and rookery for river-released cohorts (with 95% CIs)")
)
