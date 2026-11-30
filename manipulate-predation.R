source("header.R")

# Load aggregated data without detection probabilities
data <- read_excel(file.path("data", "predation", "data.xlsx")) %>%
  mutate(
    across(c(system, annual, species), factor),
    source = factor(source, levels = c("river", "estuary", "early marine")),
    cohort_id = factor(cohort_id, levels = sort(unique(as.integer(cohort_id)))),
    across(c(doy, cohort_size, detected), as.integer),
    release_date = dtt_date(release_date)
  )
distances <- read_excel(file.path("data", "predation", "distances.xlsx"))

sbf_set_sub("predation")
sbf_save_datas()
locations <- sbf_load_object("locations", sub = "detection")
sbf_save_object(locations)

# Derive detection probabilities from detection model
source("prepare-detection-predation.R")

# Combine together
source("header.R")
sbf_set_sub("predation")
data <- sbf_load_data("data")
detection_probs <- sbf_load_data("detection_probs")
locations <- sbf_load_object("locations")

data %<>% 
  left_join(
    detection_probs, 
    join_by(release_date), 
    relationship = "many-to-many"
  ) %>% 
  mutate(
    det_prob = case_when(
      location_name == "Victoria Beacon Hill Park" ~ beacon_det_prob,
      location_name == "Cowichan Estuary" ~ cowichan_det_prob,
      location_name == "Nanaimo Estuary" ~ nanaimo_det_prob,
      location_name == "Deep Bay" ~ deep_bay_det_prob,
      .default = NA
    )
  ) %>% 
  # Filter out cohorts with release dates after the last scan of both rookeries
  group_by(cohort_id) %>% 
  mutate(
    drop = if_else2(
      all(is.na(det_prob)), 
      TRUE, 
      FALSE
    ),
    det_prob = replace_na(det_prob, 1e-16)
  ) %>% 
  ungroup() %>% 
  filter(!drop) %>%  
  group_by(cohort_id) %>% 
  mutate(
    cohort_id = factor(cur_group_id()),
    location_name = factor(location_name, levels = locations)
  ) %>% 
  ungroup() %>% 
  select(
    system, doy, annual, species, source, cohort_id, cohort_size, hatchery, 
    location_name, detected, distance, release_date, det_prob
  )

sbf_save_data(data)