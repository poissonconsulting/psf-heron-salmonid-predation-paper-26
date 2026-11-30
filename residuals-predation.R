source("header.R")

options(mb.parallel = FALSE)

sbf_set_sub("predation")

analysis <- sbf_load_object("analysis")
data <- data_set(analysis)

# Multinomial residuals need a not detected row for each cohort so that the
# probabilities for each cohort sum to 1.
not_detected <- data |>
  group_by(cohort_id) |>
  mutate(detected = first(cohort_size) - sum(detected)) |>
  slice_head() |>
  ungroup() |>
  mutate(location_name = "Not Detected", distance = NA_real_, det_prob = NA_real_)

analysis$data <- data |>
  mutate(location_name = as.character(location_name)) |>
  bind_rows(not_detected) |>
  mutate(location_name = factor(location_name, levels = c(levels(data$location_name), "Not Detected"))) |>
  arrange(cohort_id, location_name)

source("residuals.R")
