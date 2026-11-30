source("header.R")

sbf_set_sub("predation")

source("models-predation.R")

data <- sbf_load_data("data")
locations <- sbf_load_object("locations")

analysis <- analyse(
  model, 
  data = data, 
  nthin = 10L,
  adapt_delta = 0.95,
  stan_engine = "cmdstan-mcmc"
)

sbf_save_object(analysis)

sbf_open_pdf("mcmc")
plot(analysis)
sbf_close_pdf()
