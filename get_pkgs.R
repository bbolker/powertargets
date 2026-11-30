## install packages needed for the powertargets project
## (no pak: CRAN via install.packages, others via remotes)
options(repos = c(CRAN = "https://cloud.r-project.org"))

pkgs <- c(
    "directlabels" ## direct labels on outcome plots (version check below)
  , "ggrepel"      ## labels on stacked outcome plots
  , "mvtnorm"      ## pmvt() in powertargets.R
  , "OwenQ"        ## exact joint (TOST-type) probabilities; quadrature fallback without it
  , "remotes"
  , "shiny"        ## app.R
  , "tikzDevice"   ## exact_fig.R (LaTeX figure for exact_calcs.qmd)
  , "tidyverse"
)

i1 <- installed.packages()
pkgs <- setdiff(pkgs, rownames(i1))
if (length(pkgs) > 0) {
    install.packages(pkgs)
}

## avoid aes_string deprecation warnings
if (packageVersion("directlabels") < "2026.4.21") {
    install.packages("directlabels")
}

## shellpipes (not on CRAN): needed by the makestuff pipeR rules
if (!"shellpipes" %in% rownames(i1)) {
    remotes::install_github("dushoff/shellpipes", upgrade = "never")
}
