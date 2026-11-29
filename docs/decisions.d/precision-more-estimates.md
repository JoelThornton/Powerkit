## 2026-11-29 · Precision planning for a risk difference, a raw mean, a paired difference and kappa

The confidence interval card (E46) gains four estimates that precision
planning in clinical and behavioural research commonly needs (Machin,
Campbell, Tan and Tan, 2009, chapters 10 and 14), each from a package:

- A difference between two independent proportions: presize's
  `prec_riskdiff()`, with Newcombe's hybrid score interval as the
  default (presize's own default: equation 10 of Newcombe, 1998, which
  presize's help cites, built on Wilson's interval for each proportion,
  the default of the card's single-proportion plan), and Miettinen-Nurminen,
  Agresti-Caffo and the Wald interval as options. The Wald interval is
  kept because it is the textbook formula researchers compare with.
- A mean and the mean of paired differences in the outcome's own units:
  presize's `prec_mean()`, the t interval. Machin and colleagues' formula
  uses z, which gives slightly smaller samples (157.4 against 160 for an
  SD of 0.32 and a width of 0.1); the t interval is the one researchers
  report, so it is the only option.
- Kappa: kappaSize's `CIBinary()` to `CI5Cats()` (Donner and Rotondi's
  goodness-of-fit approach) for an interval symmetric about the expected
  kappa. presize's `prec_kappa()` wraps the same functions but passes
  twice the alpha (a 95% interval planned as a 90% one), so powerkit
  calls kappaSize directly. For Machin and colleagues' Example 14.4 this
  gives 1,547 subjects against their 1,516 (a different large-sample
  formula); simulated Fleiss kappas at 1,547 give the planned width.

Recommendation for the maintainer: keep these defaults (Newcombe for the
risk difference, t for raw means, kappaSize for kappa).
