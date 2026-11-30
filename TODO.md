## new

* Look at power excluding wrong-sign outcomes
    * now a sum over the signed cells from `cellprob_exact()` (no simulation needed); same distinction as `power.t.test(strict = FALSE)` vs `strict = TRUE`
* JD: figure out what's up with `moretargets.qmd`
* Exact calculations (`powertargets_exact.R`) make several items below cheap:
    * equivalence/non-inferiority comparisons: the joint probability P(lwr > a, upr < b) *is* TOST equivalence power, and single-endpoint probabilities are non-inferiority/superiority power
    * solving for n: a full outcome table takes < 1 ms, so `uniroot()` on (continuous) n, then round up, is practical
    * Shiny app: fine/log-spaced n grids and smooth curves are nearly free; `app.R` (and `moretargets.qmd`) still use `tabfun()` simulations
* LLM-generated description (with picture) of the exact, bivariate-noncentral-t calculation: `exact_calcs.qmd`

## Clarity categories

* spreadsheet in `categories.tsv`
* do we need to explicitly label categories? Alternatively, if we have sign and magnitude labeled, then most other categorizations can be computed ...

## graph/presentation fussing

* add titles to plots based on attributes (carrying info about parameters) ?
* work on category labels/worry about opposite-sign results
	* Start in clarityFuns.R
	* Need code for merging categories
* make comparisons with power for sign detection, equivalence, non-inferiority ...
* Shiny app
    * logarithmic spacing in sequence?
    * smooth instead of line?
    * self-contained (no source()) ?
* solve for n etc? (needs some thought about interface)

## publication info

* American Statistician
  * sharing policy https://authorservices-taylorandfrancis-com.libaccess.lib.mcmaster.ca/research-impact/sharing-versions-of-journal-articles/ (US$3650 to publish open access; otherwise, can post to institutional repository (MacSphere) with a 12-month embargo for Sci/Tech/Medicine, 18 months for Soc Sci/Humanities
  * Not sure how MacSphere handles embargos
     * post after end of embargo?
     * post as "Mac only" and manually switch to open at end of embargo?
     * (ideally) post as "Mac only until end of embargo" ?
     * Questions to https://macsphere.mcmaster.ca/feedback
 * from [aims and scope](https://www-tandfonline-com.libaccess.lib.mcmaster.ca/journals/utas20/about-this-journal#aims-and-scope): General section includes "commentaries, or informative essays, that provide viewpoints and perspective on statistical topics of general interest (these are similar in spirit to Letters to the Editor but involve longer discussions of background, issues, and perspective);"
 * [instructions for authors](https://www-tandfonline-com.libaccess.lib.mcmaster.ca/action/authorSubmission?show=instructions&journalCode=utas20)
    
