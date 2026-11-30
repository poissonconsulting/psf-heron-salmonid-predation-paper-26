if (FALSE) {
  # Install packages
  source("install-packages.R")
  # Install cmdstan if needed
  source("install-cmdstan.R")
}

# Detection model
source("manipulate-detection.R")
source("analyse-detection.R")
source("predict-detection.R")
source("sensitivity-detection.R")

# Predation model
source("manipulate-predation.R")
source("analyse-predation.R")
source("predict-predation.R")
source("residuals-predation.R")
source("sensitivity-predation.R")
