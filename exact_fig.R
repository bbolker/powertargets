## Outcome regions in the (estimate, CI half-width) plane for exact_calcs.qmd.
## Writes exact_fig.tex (standalone TikZ); the Makefile turns it into .pdf/.png.
## For other parameter values, call exact_fig() with different arguments.
source(here::here("powertargets_funs.R"))
source(here::here("powertargets_exact.R"))
source(here::here("exact_fig_funs.R"))
theme_set(theme_bw())

p <- exact_fig(n = 17, delta = 0.5, sd = 1, s = 1, conf.level = 0.95,
               probs = c(0.5, 0.8, 0.9))
save_exact_fig(p, here::here("exact_fig.tex"))
