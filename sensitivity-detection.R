source("header.R")

sbf_set_sub("detection")
locations <- sbf_load_object("locations")

loc <- "Cowichan Estuary"
for (loc in locations) {
  print(loc)
  sbf_set_sub("detection", loc)
  
  source("sensitivity.R")
}
