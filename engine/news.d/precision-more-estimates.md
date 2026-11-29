* Engine: four more estimates for precision planning (design
  `precision`). `risk_difference`: the difference between two groups'
  proportions, presize's `prec_riskdiff()` (Newcombe's hybrid score
  interval by default, presize's own default; Miettinen-Nurminen,
  Agresti-Caffo and Wald on request), two equal groups. `mean` and
  `paired_mean_difference`: a mean, or the mean of paired differences, in
  the outcome's own units, presize's `prec_mean()` (the t interval).
  `kappa`: kappaSize's `CIBinary()`, `CI3Cats()`, `CI4Cats()` and
  `CI5Cats()` for an interval from kappa - width / 2 to kappa + width / 2
  (two to five categories, two to six raters); at a given n, the
  narrowest such width for which kappaSize needs no more than n
  (`precision_kappa_width()`). Not presize's `prec_kappa()`, which passes
  kappaSize twice the alpha asked for (docs/upstream-questions.md).
  Example specs, unit tests, exported scripts and simulation checks in
  `test-validation-precision.R` (Newcombe's interval, the t interval and
  the spread of simulated Fleiss kappas), with published-example
  placeholders. Machin, Campbell, Tan and Tan (2009), Examples 10.5, 10.9,
  10.10 and 14.4, give 388 per group, 158 (their software; 160 here, by
  the t interval), 24 and 1,516 (1,547 here, kappaSize's
  goodness-of-fit approach).
* App: the confidence interval card (E46) offers the four estimates, with
  their inputs, interval choice and wording on the result.
