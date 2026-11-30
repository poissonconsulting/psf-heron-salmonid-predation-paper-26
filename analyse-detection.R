source("header.R")

sbf_set_sub("detection")
locations <- sbf_load_object("locations")

source("models-detection.R")

loc <- "Nanaimo Estuary"

for (loc in locations) {
  print(loc)
  sbf_set_sub("detection", loc)
  
  data <- sbf_load_data("data") %>% 
    mutate(location_name = factor(location_name))

  nthin <- 10L

  if (loc == "Nanaimo Estuary") {
    nthin <- 30L
    model <- model_nanaimo
  } else if (loc == "Cowichan Estuary") {
    model <- model_cowichan
  } else {
    model <- model_other
  }

  analysis <- analyse(
    model, 
    data = data, 
    nthin = nthin, 
    stan_engine = "cmdstan-mcmc", 
    adapt_delta = 0.99,
    max_treedepth = 12
  )
  sbf_save_object(analysis)

  sbf_open_pdf("mcmc")
  plot(analysis)
  sbf_close_pdf()
}
