## Exact outcome probabilities for the equal-variance two-sample t-test CI,
## replacing the simulations in powertargets_funs.R.
##
## Setup (as in simfun_fast()): the estimated difference is
##   D ~ N(delta, sigma_d^2),   sigma_d = sd * sqrt(2/n),
## the estimated SE is W = sigma_d * sqrt(V/nu), V ~ chisq(nu), nu = 2(n-1),
## independent of D, and the CI is D +/- q W with q = qt(1 - alpha/2, nu).
##
## Single-endpoint events are noncentral t CDFs, since (D - c)/W ~ t(nu, ncp)
## with ncp = (delta - c)/sigma_d:
##   P(lwr > c) = P((D - c)/W >  q),   P(upr < c) = P((D - c)/W < -q).
## Events constraining both endpoints, P(lwr > a, upr < b), are joint
## probabilities for two noncentral t variables sharing a denominator (Owen
## 1965's bivariate noncentral t; the same quantity as the exact power of a
## TOST equivalence test, OwenQ::powen4()). They are not differences
## of univariate CDFs. Every outcome cell is a +/- combination of these
## (inclusion-exclusion), so the whole table needs 6 pt() calls plus 3
## joint probabilities, for (a, b) = (-s, 0), (0, s), (-s, s).

#' P(lwr > a, upr < b): the joint ("TOST") probability
#'
#' Uses Owen's (1965) algorithm for integer nu, OwenQ::powen4(), when the
#' OwenQ package is installed; otherwise numerical quadrature
#' (joint_prob_quad()). The two agree to ~1e-11.
#' @param use_owen use OwenQ::powen4()?
joint_prob <- function(a, b, delta, sigma_d, q, nu,
                       use_owen = requireNamespace("OwenQ", quietly = TRUE)) {
  if (a >= b) return(0)  ## lwr < upr always
  if (is.infinite(a) && is.infinite(b)) return(1)
  if (is.infinite(b)) return(pt( q, nu, ncp = (delta - a)/sigma_d, lower.tail = FALSE))
  if (is.infinite(a)) return(pt(-q, nu, ncp = (delta - b)/sigma_d))
  if (use_owen) {
    ## P(T1 > q, T2 < -q), T1 = (D - a)/W, T2 = (D - b)/W
    return(OwenQ::powen4(nu, q, -q, (delta - a)/sigma_d, (delta - b)/sigma_d))
  }
  joint_prob_quad(a, b, delta, sigma_d, q, nu)
}

#' quadrature version of joint_prob(), for finite a < b
#'
#' Given W the CI half-width h = qW is fixed and the event is
#' a + h < D < b - h, possible only when h < (b - a)/2. Integrating over
#' u = pchisq(V, nu) on that finite range gives a smooth integrand.
joint_prob_quad <- function(a, b, delta, sigma_d, q, nu) {
  u_max <- pchisq(nu*((b - a)/(2*q*sigma_d))^2, df = nu)
  integrand <- function(u) {
    h <- q*sigma_d*sqrt(qchisq(u, df = nu)/nu)
    pmax(pnorm(b - h, delta, sigma_d) - pnorm(a + h, delta, sigma_d), 0)
  }
  integrate(integrand, 0, u_max, rel.tol = 1e-10)$value
}

#' probabilities of the 10 (lwr, upr) cells defined by the marks -s, 0, s
#' @param n sample size per group
#' @param delta true difference between means
#' @param sd standard deviation of observations
#' @param s SESOI (cutoff between small and large effects)
#' @param conf.level confidence level
#' @return data frame with columns lwr, upr (1-based index of the interval
#'   between marks containing each endpoint, as in clarityFuns.R) and prob
cellprob_exact <- function(n, delta = 1, sd = 1, s = 1, conf.level = 0.95) {
  nu <- 2*(n-1)
  sigma_d <- sd*sqrt(2/n)
  q <- qt((1-conf.level)/2, df = nu, lower.tail = FALSE)
  m <- c(-Inf, -s, 0, s, Inf)
  G <- function(a, b) joint_prob(a, b, delta, sigma_d, q, nu)
  cells <- subset(expand.grid(lwr = 1:4, upr = 1:4), lwr <= upr)
  ## P(m[i] < lwr < m[i+1], m[j] < upr < m[j+1]) by inclusion-exclusion
  cells$prob <- with(cells,
                     mapply(function(i, j) {
                       G(m[i], m[j+1]) - G(m[i+1], m[j+1]) -
                         G(m[i], m[j]) + G(m[i+1], m[j])
                     }, lwr, upr))
  cells
}

## map the (lwr, upr) cells onto the six Dushoff outcome levels (levs in
## powertargets_funs.R), pooling each cell with its mirror image
cell_to_lev <- c("1_1" = 1, "4_4" = 1,
                 "1_2" = 2, "3_4" = 2,
                 "2_2" = 3, "3_3" = 3,
                 "2_3" = 4,
                 "1_3" = 5, "2_4" = 5,
                 "1_4" = 6)

#' exact analogue of tabfun(): probabilities of the six outcome levels
#' @inheritParams cellprob_exact
tabfun_exact <- function(n, delta = 1, sd = 1, s = 1, conf.level = 0.95) {
  cc <- cellprob_exact(n, delta, sd, s, conf.level)
  lev <- cell_to_lev[paste(cc$lwr, cc$upr, sep = "_")]
  res <- tapply(cc$prob, factor(levs[lev], levels = levs), sum)
  res[is.na(res)] <- 0
  res
}

#' exact analogue of nsimfun()
nexactfun <- function(nvec, ...) {
  (lapply(nvec, tabfun_exact, ...)
    |> do.call(what = rbind)
    |> f_lengthen(nvec)
  )
}
