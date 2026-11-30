# psf-heron-salmonid-predation-paper-26

Analysis code for estimating heron predation rates on tagged juvenile salmonids using tag detections at four heron rookeries: Victoria Beacon Hill Park, Cowichan Estuary, Nanaimo Estuary, and Deep Bay.

## Analyses

The analysis has two parts.

1. Detection: a Cormack-Jolly-Seber model is fitted to repeat scans of each rookery to estimate the annual persistence of tags and the probability that a tag present at a rookery is detected on a visit.
2. Predation: the detection estimates are used to correct the number of tags in each released cohort that were detected at each rookery, and a model estimates the predation rate by origin, tagging period, day of year, year, species, river system, and distance between the river mouth and the rookery.

All models are Bayesian and are fitted in Stan through the embr and smbr2 packages.

## Requirements

- R (>= 4.1)
- A C++ toolchain for compiling Stan models (Xcode Command Line Tools on macOS or Rtools on Windows)
- CmdStan
- The R packages listed in `install-packages.R`


To install the R packages and CmdStan, run

```r
source("install-packages.R")
source("install-cmdstan.R")
```

## Running the analysis

Run `zzz-run-all.R` to run every script in order.

The scripts for each part are run in the following order.

| Script | Purpose |
|---|---|
| `manipulate-*.R` | Read the prepared data and save it for use in the models |
| `models-*.R` | Define the models (sourced by `analyse-*.R`) |
| `analyse-*.R` | Fit the models |
| `predict-*.R` | Generate coefficient tables, convergence summaries, and prediction plots |
| `residuals-predation.R` | Calculate and plot multinomial residuals for the predation model |
| `sensitivity-*.R` | Assess prior and likelihood sensitivity using power-scaling |

`prepare-detection-predation.R` is sourced by `manipulate-predation.R` and uses the fitted detection models to estimate the detection probability at each rookery for every released cohort.
The detection models must therefore be fitted before running `manipulate-predation.R`.

## Files

- `header.R`: loads packages, sets options, and defines constants used across scripts
- `functions.R`: helper functions
- `*.stan`: Stan model code
- `residuals.R` and `sensitivity.R`: shared code sourced by the topic-specific residuals and sensitivity scripts
- `data/`: prepared data as Excel files for the detection (one folder per rookery) and predation models

## Outputs

All outputs are saved to `output/` using subfoldr2, organised by model (`detection/<rookery>` and `predation`).

- `objects/`: fitted model objects
- `tables/`: coefficient, convergence, and sensitivity tables
- `plots/`: prediction and residual plots

## License

The code and data are licensed under the [Creative Commons Attribution 4.0 International License (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).
