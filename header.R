library(embr)
library(smbr2)
library(subfoldr2)
library(newdata)
library(mcmcr)
library(mcmcdata)
library(term)
library(extras)
library(tidyplus)
library(dttr2)
library(poisplot)
library(poispalette)
library(tidyverse)
library(magrittr)
library(glue)
library(scales)
library(readxl)

dtt_set_default_tz("Etc/GMT+8")

theme_set(theme_Poisson())
options(sbf.ask = FALSE)

doFuture::registerDoFuture()
future::plan(future::multisession, workers = 4)
doRNG::registerDoRNG()

set_analysis_mode("report")
options(mcmcderive.silent = TRUE)
options(mb.dcjs = 0.1)

sbf_set_main("output")
sbf_reset_sub()

rm(list = ls())
graphics.off()

source("functions.R")

pred_rate_units <- "(individuals per 10,000 individuals)"

dist_val <- 5.51 # km between system mouth and rookery for predictions
# (mean of distance between the four rookeries and their nearest river)