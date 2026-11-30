## Geometry of the exact outcome calculation (see exact_calcs.qmd):
## outcome cells in the plane of the estimate D and the CI half-width h = qW,
## with contours of the joint density of (D, h). Writes exact_fig.tex
## (standalone TikZ, via tikzDevice); the Makefile turns it into .pdf/.png.
library(ggplot2)
library(tikzDevice)
theme_set(theme_bw())
source(here::here("powertargets_funs.R"))
source(here::here("powertargets_exact.R"))

n <- 17; delta <- 0.5; s <- 1; conf.level <- 0.95
nu <- 2*(n-1)
sigma_d <- sqrt(2/n)
q <- qt((1+conf.level)/2, nu)
xlim <- c(-2.2, 2.6); hmax <- 1.6

## In endpoint coordinates (u, w) = (lwr, upr) each cell is a rectangle;
## D = (u + w)/2, h = (w - u)/2 rotates it into the (D, h) plane.
## Large finite values stand in for +/-Inf; the panel clips them.
big <- 10
m <- c(-big, -s, 0, s, big)
cells <- subset(expand.grid(lwr = 1:4, upr = 1:4), lwr <= upr)
cell_polys <- do.call(rbind, lapply(seq_len(nrow(cells)), function(k) {
  i <- cells$lwr[k]; j <- cells$upr[k]
  u <- m[c(i, i+1, i+1, i)]
  w <- m[c(j, j, j+1, j+1)]
  data.frame(cell = k, D = (u + w)/2, h = (w - u)/2,
             outcome = levs[cell_to_lev[paste(i, j, sep = "_")]])
}))
cell_polys$outcome <- factor(cell_polys$outcome, levels = levs)

## boundaries: lwr = c is h = D - c, upr = c is h = c - D
bounds <- rbind(data.frame(slope =  1, intercept = -c(-s, 0, s), endpoint = "$\\ell = c$"),
                data.frame(slope = -1, intercept =  c(-s, 0, s), endpoint = "$u = c$"))

## joint density of (D, h): D ~ N(delta, sigma_d^2) independent of
## h = q sigma_d sqrt(V/nu), V ~ chisq(nu)
dens_h <- function(h) {
  v <- nu*(h/(q*sigma_d))^2
  dchisq(v, nu) * 2*nu*h/(q*sigma_d)^2
}
gr <- expand.grid(D = seq(xlim[1], xlim[2], length.out = 481),
                  h = seq(0.001, hmax, length.out = 400))
gr$dens <- dnorm(gr$D, delta, sigma_d) * dens_h(gr$h)
## contour levels enclosing 50%, 90% and 99% of the probability
cell_area <- diff(range(gr$D))/480 * diff(range(gr$h))/399
dd <- sort(gr$dens, decreasing = TRUE)
cum <- cumsum(dd)*cell_area
hpd_levels <- sapply(c(0.5, 0.9, 0.99), function(p) dd[which(cum >= p)[1]])

## the event 0 < lwr, upr < s: a triangle, needing the joint distribution
tost <- data.frame(D = c(0, s, s/2), h = c(0, 0, s/2))

## LaTeX line breaks in the category labels
lev_tex <- sprintf("\\begin{tabular}[c]{@{}l@{}}%s\\end{tabular}",
                   gsub("\n", "\\\\\\\\", levs))

p <- ggplot(mapping = aes(D, h)) +
  geom_polygon(data = cell_polys, aes(group = cell, fill = outcome), alpha = 0.55) +
  geom_contour(data = gr, aes(z = dens), breaks = hpd_levels,
               colour = "black", linewidth = 0.35) +
  geom_abline(data = bounds, aes(slope = slope, intercept = intercept,
                                 linetype = endpoint), linewidth = 0.4) +
  geom_polygon(data = tost, fill = NA, colour = "black", linewidth = 1.1) +
  scale_fill_manual(name = "outcome", values = oi3, breaks = levs, labels = lev_tex) +
  scale_linetype_manual(values = c("solid", "22"), guide = "none") +
  scale_x_continuous(breaks = c(-s, 0, delta, s),
                     labels = c("$-s$", "$0$", "$\\delta$", "$s$"),
                     expand = c(0, 0)) +
  scale_y_continuous(breaks = c(0.5, 1, 1.5)*s, labels = c("$s/2$", "$s$", "$3s/2$"),
                     expand = c(0, 0)) +
  coord_fixed(xlim = xlim, ylim = c(0, hmax)) +
  labs(x = "estimate $D$", y = "CI half-width $h = qW$") +
  theme(legend.key.height = grid::unit(2.5, "lines"),
        legend.text = element_text(size = 9),
        panel.grid = element_blank())

tikz(here::here("exact_fig.tex"), standAlone = TRUE, width = 7.5, height = 3.3)
print(p)
invisible(dev.off())
