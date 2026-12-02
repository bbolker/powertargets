## Geometry of the exact outcome calculation (see exact_calcs.qmd):
## outcome cells in the plane of the estimate D and the CI half-width h = qW,
## with contours of the joint density of (D, h).
## Needs levs, oi3 (powertargets_funs.R) and cell_to_lev (powertargets_exact.R).
library(ggplot2)

#' joint density of (D, h): D ~ N(delta, sigma_d^2) independent of
#' h = q sigma_d sqrt(V/nu), V ~ chisq(nu)
dens_Dh <- function(D, h, delta, sigma_d, q, nu) {
  v <- nu*(h/(q*sigma_d))^2
  dnorm(D, delta, sigma_d) * dchisq(v, nu) * 2*nu*h/(q*sigma_d)^2
}

#' density levels whose contours enclose the given probabilities (HPD regions)
hpd_levels <- function(probs, delta, sigma_d, q, nu, ngrid = 500) {
  ## the grid covers essentially all the mass, independent of the plotting window
  Dr <- delta + c(-6, 6)*sigma_d
  hr <- q*sigma_d*sqrt(qchisq(c(1e-8, 1 - 1e-8), nu)/nu)
  gr <- expand.grid(D = seq(Dr[1], Dr[2], length.out = ngrid),
                    h = seq(hr[1], hr[2], length.out = ngrid))
  dd <- sort(dens_Dh(gr$D, gr$h, delta, sigma_d, q, nu), decreasing = TRUE)
  cum <- cumsum(dd) * diff(Dr)*diff(hr)/(ngrid - 1)^2
  sapply(probs, function(p) dd[which(cum >= p)[1]])
}

#' outcome-region figure
#' @param n observations per group
#' @param delta true difference
#' @param sd residual standard deviation (sigma)
#' @param s SESOI
#' @param conf.level CI coverage
#' @param probs probabilities enclosed by the density contours
#' @param xlim,hmax plotting window (default: wide enough for the marks and most of the density)
#' @param alpha opacity of the region fills
#' @param dark multiplier applied to the RGB values for the negative (mirror-image) regions
#' @param legend_order order of the levels (indices into levs) in the legend; the default
#'   follows the regions from top to bottom of the plot
#' @param relabel legend labels that replace entries of levs in this figure only, named by
#'   level index; the default gives the sign-symmetric cell a sign-neutral name
#' @return a ggplot object with TikZ-ready labels
exact_fig <- function(n = 17, delta = 0.5, sd = 1, s = 1, conf.level = 0.95,
                      probs = c(0.5, 0.8, 0.9),
                      xlim = NULL, hmax = NULL,
                      alpha = 0.55, dark = 0.6,
                      legend_order = c(6, 5, 2, 1, 4, 3),
                      relabel = c("4" = "Clearly small,\nsign unclear")) {
  nu <- 2*(n-1)
  sigma_d <- sd*sqrt(2/n)
  q <- qt((1+conf.level)/2, nu)
  hq <- q*sigma_d*sqrt(qchisq(0.995, nu)/nu)
  if (is.null(xlim)) xlim <- c(min(-2.2*s, delta - 1.2*hq),
                               max( 2.2*s, delta + 1.2*hq))
  if (is.null(hmax)) hmax <- max(1.6*s, 1.2*hq)

  ## In endpoint coordinates (u, w) = (lwr, upr) each cell is a rectangle;
  ## D = (u + w)/2, h = (w - u)/2 rotates it into the (D, h) plane.
  ## Large finite values stand in for +/-Inf; the panel clips them.
  big <- 10*max(abs(xlim), hmax)
  m <- c(-big, -s, 0, s, big)
  cells <- subset(expand.grid(lwr = 1:4, upr = 1:4), lwr <= upr)
  ## cell (i, j) mirrors cell (5-j, 5-i): i + j < 5 is the negative member of a pair,
  ## i + j == 5 a cell that is its own mirror image
  cell_polys <- do.call(rbind, lapply(seq_len(nrow(cells)), function(k) {
    i <- cells$lwr[k]; j <- cells$upr[k]
    lev <- cell_to_lev[[paste(i, j, sep = "_")]]
    data.frame(cell = k,
               D = (m[c(i, i+1, i+1, i)] + m[c(j, j, j+1, j+1)])/2,
               h = (m[c(j, j, j+1, j+1)] - m[c(i, i+1, i+1, i)])/2,
               key = paste0(if (i + j < 5) "neg" else "pos", lev))
  }))

  ## fill keys and colours; negative regions are a darker shade of the same colour
  nlev <- length(levs)
  pos_col <- setNames(oi3[seq_len(nlev)], paste0("pos", seq_len(nlev)))
  neg_col <- setNames(adjustcolor(pos_col, red.f = dark, green.f = dark, blue.f = dark),
                      paste0("neg", seq_len(nlev)))
  fills <- adjustcolor(c(neg_col, pos_col), alpha.f = alpha)
  names(fills) <- c(names(neg_col), names(pos_col))
  ## levels with no negative member get a blank slot in the left legend column
  has_neg <- seq_len(nlev) %in%
    cell_to_lev[paste(cells$lwr, cells$upr, sep = "_")[cells$lwr + cells$upr < 5]]
  neg_keys <- ifelse(has_neg, paste0("neg", seq_len(nlev)), paste0("blank", seq_len(nlev)))
  fills[paste0("blank", which(!has_neg))] <- NA

  ## labels: negative versions swap the signs in the level names;
  ## relabelled levels are applied after the swap, so they are used as given
  ## LaTeX line breaks for tikzDevice
  neg_levs <- gsub("@", "negative",
                   gsub("negative", "positive", gsub("positive", "@", levs)))
  tex <- function(x) sprintf("\\begin{tabular}[c]{@{}l@{}}%s\\end{tabular}",
                             gsub("\n", "\\\\\\\\", x))
  pos_levs <- levs
  pos_levs[as.integer(names(relabel))] <- relabel
  neg_levs[as.integer(names(relabel))] <- relabel
  labs <- setNames(c(ifelse(has_neg, tex(neg_levs), ""), tex(pos_levs)),
                   c(neg_keys, names(pos_col)))
  ## two legend columns (negative | positive), rows in legend_order
  keys <- c(neg_keys[legend_order], names(pos_col)[legend_order])

  ## boundaries: lwr = c is h = D - c, upr = c is h = c - D
  bounds <- rbind(data.frame(slope =  1, intercept = -c(-s, 0, s), endpoint = "lwr"),
                  data.frame(slope = -1, intercept =  c(-s, 0, s), endpoint = "upr"))

  gr <- expand.grid(D = seq(xlim[1], xlim[2], length.out = 481),
                    h = seq(0.001*hmax, hmax, length.out = 400))
  gr$dens <- dens_Dh(gr$D, gr$h, delta, sigma_d, q, nu)
  brks <- hpd_levels(probs, delta, sigma_d, q, nu)

  ## the event 0 < lwr, upr < s: a triangle, needing the joint distribution
  tost <- data.frame(D = c(0, s, s/2), h = c(0, 0, s/2))

  ## x ticks at the marks and at delta (dropped if it coincides with a mark)
  xb <- c("$-s$" = -s, "$0$" = 0, "$s$" = s)
  if (all(abs(xb - delta) > 1e-8)) xb <- sort(c(xb, "$\\delta$" = delta))
  ## y ticks at multiples of s/2 (k halves)
  k <- seq_len(floor(2*hmax/s))
  yb <- k*s/2
  ylab <- ifelse(k %% 2 == 1, sprintf("$%ds/2$", k), sprintf("$%ds$", k %/% 2))
  ylab <- sub("$1s", "$s", ylab, fixed = TRUE)

  ggplot(mapping = aes(D, h)) +
    geom_polygon(data = cell_polys, aes(group = cell, fill = key)) +
    geom_contour(data = gr, aes(z = dens), breaks = brks,
                 colour = "black", linewidth = 0.35) +
    geom_abline(data = bounds, aes(slope = slope, intercept = intercept,
                                   linetype = endpoint), linewidth = 0.4) +
    geom_polygon(data = tost, fill = NA, colour = "black", linewidth = 1.1) +
    scale_fill_manual(name = NULL, values = fills, limits = keys, breaks = keys,
                      labels = unname(labs[keys]), na.value = NA,
                      guide = guide_legend(ncol = 2, byrow = FALSE)) +
    scale_linetype_manual(values = c(lwr = "solid", upr = "22"), guide = "none") +
    scale_x_continuous(breaks = unname(xb), labels = names(xb), expand = c(0, 0)) +
    scale_y_continuous(breaks = yb, labels = ylab, expand = c(0, 0)) +
    coord_fixed(xlim = xlim, ylim = c(0, hmax)) +
    labs(x = "estimate $D$", y = "CI half-width $h = qW$") +
    theme(legend.key.height = grid::unit(2.5, "lines"),
          legend.text = element_text(size = 9),
          panel.grid = element_blank())
}

#' write a figure as standalone TikZ (compile with pdflatex)
save_exact_fig <- function(p, file, width = 9, height = 3.2) {
  tikzDevice::tikz(file, standAlone = TRUE, width = width, height = height)
  print(p)
  invisible(dev.off())
}
