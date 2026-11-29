* Engine: when a design's smallest sample size (`minimum_n()`: for
  example 10 for the reliability tests and survival, 20 for dyadic and
  IRT designs) already gives at least the target power, the required n is
  that minimum, not the smallest n that reaches the target. `run_spec()`
  now says so with `n_required$at_minimum = TRUE` (`at_design_minimum()`
  in `search_n.R`, for the exact and the simulated searches). Found by
  comparing the ICC test with Machin, Campbell, Tan and Tan (2009),
  Table 14.6, where 42 cells need 3 to 9 subjects and powerkit gave 10.
* App: the result's power sentence, the methods paragraph and the ethics
  and funding text no longer call such an N "the smallest number giving at
  least the target power"; they say it is the smallest sample powerkit
  plans for the design, and that a smaller study might also reach the
  target (`design_minimum_note()`).
