edit_stage_recap <- function(x, var = "stage") {
  original_levels <- levels(x[[var]])
  new_levels <- c(original_levels[-1], "Fix edit_stage_recap() function")
  recode_map <- setNames(original_levels, new_levels)
  x[[var]] <- suppressWarnings(fct_recode(x[[var]], !!!recode_map))
  x
}

scale_y_predation <- function(...) {
  scale_y_continuous(
    name = "Predation Rate (ind/10,000 ind)",
    labels = \(x) x * 10000,
    ...
  )
}
