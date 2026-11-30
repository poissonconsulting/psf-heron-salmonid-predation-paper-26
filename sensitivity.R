analysis <- sbf_load_object("analysis")

sensitivity_term <- sensitivity(analysis, by = "term") |>
  as_tibble() |>
  mutate(term = as_term(term),
         parameter = pars_terms(term)) |>
  select(parameter, term, prior_cjs = prior, lik_cjs = likelihood) |>
  filter(!is.nan(prior_cjs)) |>
  mutate(weak_prior = prior_cjs < getOption("mb.dcjs", 0.05),
         strong_data = lik_cjs >= getOption("mb.dcjs", 0.05),
    across(c(prior_cjs, lik_cjs), \(x) round(x, 3))) |>
  arrange(term)

sbf_save_table(
  sensitivity_term,
  x_name = "sensitivity_term",
  caption = "Model sensitivity by fixed terms",
  report = FALSE
)

sensitivity_parameter_all <- sensitivity_term |>
  group_by(parameter, weak_prior, strong_data) |>
  summarise(prior_cjs = max(prior_cjs),
            lik_cjs = min(lik_cjs),
            nterms = n(),
            .groups = "drop") |>
  select(parameter, nterms, prior_cjs, lik_cjs, weak_prior, strong_data) |>
  arrange(parameter, weak_prior, strong_data)

sbf_save_table(
  sensitivity_parameter_all,
  caption = "Model sensitivity by parameter",
  report = FALSE
)

sensitivity_parameter <- sensitivity_parameter_all |>
  filter(!weak_prior | !strong_data)

if(nrow(sensitivity_parameter) != 0) {
  print(sensitivity_parameter)
}

sbf_save_table(
  sensitivity_parameter,
  caption = "Model sensitivity by parameter for strong priors and/or weak data",
  report = nrow(sensitivity_parameter) != 0
)

sensitivity <- sensitivity_parameter_all |>
  group_by(weak_prior, strong_data) |>
  summarise(prior_cjs = max(prior_cjs),
            lik_cjs = min(lik_cjs),
            nterms = sum(nterms),
            .groups = "drop") |>
  select(nterms, prior_cjs, lik_cjs, weak_prior, strong_data) |>
  arrange(weak_prior, strong_data)

print(sensitivity)

sbf_save_table(
  sensitivity,
  caption = "Model sensitivity"
)
