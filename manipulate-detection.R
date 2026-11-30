source("header.R")

# README: note that the order of this vector matters for the predation model 
# downstream. Do not change.
locations <- c(
  "Victoria Beacon Hill Park", 
  "Cowichan Estuary", 
  "Nanaimo Estuary", 
  "Deep Bay"
)

for (loc in locations) {
  data <- read_excel(file.path("data", "detection", loc, "data.xlsx")) %>%
    mutate(
      date = factor(date),
      individual = factor(individual)
    )
  sbf_set_sub("detection", loc)
  sbf_save_data(data)
}

sbf_set_sub("detection")
sbf_save_object(locations)