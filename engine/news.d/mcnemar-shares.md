* Engine: a McNemar spec can give the effect as each condition's share of
  yes and the correlation (phi) between the two conditions' answers
  (`population > marginal`, with `p_first`, `p_second` and `r`), as
  studies usually report it. `validate_spec()` works out the discordant
  shares from these with pwrss's `joint.probs.2x2()` (Zhang, Cao & Ahn,
  2017, in its help), and a correlation the two shares can't have is
  refused in plain words. `implied_effect_size()` returns the discordant
  shares for the input screen, and the exported script shows the call
  (`mcnemar-marginal.R`, `test-mcnemar-marginal.R`).
* App: McNemar's screen asks how the proportions are given, with nothing
  chosen: the shares who say yes in one condition only, or each
  condition's share of yes and how related the answers are (not for the
  smallest detectable effect). The result and the write-up give the
  discordant shares worked out. An analysis saved earlier opens on the
  discordant shares (`test-mcnemar-shares.R`).
