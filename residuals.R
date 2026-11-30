if (!exists("analysis")) {
  analysis <- sbf_load_object("analysis")
}
data <- data_set(analysis)

data$residual <- residuals(analysis)$estimate

gp <- data |>
  ggplot() +
  aes(x = residual) +
  geom_histogram(color = "white", binwidth = 1/4) +
  geom_vline(xintercept = 0, linetype = "dotted") +
  scale_x_continuous("Deviance Residual") +
  scale_y_continuous("Frequency") +
  expand_limits(x = 0) +
  NULL

sbf_open_window()
sbf_print(gp)

sbf_save_plot(x_name = "res_hist", caption = "Frequency distribution of deviance residuals.",
              report = FALSE)

data$fit <- fitted(analysis)$estimate

gp <- data |>
  ggplot() +
  aes(x = fit, y = residual) +
  geom_point(alpha = 1/5) +
  geom_hline(yintercept = 0, linetype = "dotted") +
  scale_x_continuous("Fit") +
  scale_y_continuous("Deviance Residual") +
  expand_limits(y = 0) +
  NULL

sbf_open_window()
sbf_print(gp)

sbf_save_plot(x_name = "res_fit", caption = "Deviance residuals by fit.", report = FALSE)

ppc <-  posterior_predictive_check(analysis, sd = FALSE) |>
  print()

sbf_save_table(ppc, caption = "Model posterior predictive checks")
