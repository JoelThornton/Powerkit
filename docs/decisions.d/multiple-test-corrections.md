## 2026-12-02 · Several tests: ask the claim, name the correction, plan at its strictest level

The input screen's question "How many tests does your conclusion rest on?"
starts with no answer, as the significance level does: whether a
conclusion rests on one test or several is the researcher's to say, and a
preselected "One test" let a study of several confirmatory tests go
uncorrected without the question being read.

When the claim is corrected ("several claims from a related group,
corrected as a group", or "any of several"), the researcher may name the
method they will report (optional: every method but Šidák's is planned
at the same level, so the choice names the method in the write-up; left
blank, the test is planned at Bonferroni's level), chosen by purpose. For confirmatory tests,
where one false positive would undermine the conclusion, the menu marks
Holm's method as recommended: it controls the same familywise error as
Bonferroni's under any dependence and never has less power; Bonferroni's,
Holm-Šidák, Šidák's and Hochberg's are the alternatives. For exploratory
tests it marks Benjamini and Hochberg's false discovery rate as
recommended (Benjamini & Hochberg, 1995), which controls the expected
share of false positives among significant results rather than the
chance of any. The question's help says that adjusted p-values and a
lowered significance level are the same correction written two ways. A single test's power under a stepwise method depends on the other
tests' p-values, which are unknown when planning, so each test is planned
at the strictest level its method can apply to it: alpha / k for
Bonferroni's, Holm's, Hochberg's and the false discovery rate (each
rejects any p-value at or below alpha / k), and 1 - (1 - alpha)^(1/k) for
Šidák's and Holm-Šidák. The power shown is therefore a lower bound under
the stepwise methods, so the sample size may be a little larger than they
need; the result and write-up say so. No setting changes this, because
any less strict level could overstate the power. Planning a stepwise method's actual power needs
all the tests simulated together; whole-study simulation, which uses
Bonferroni's level, is where that would be added.

Study plans and whole-study simulation gain the "corrected as a group"
claim, so the choice offered on a single input screen is also available
for a plan. The significance level's prompt and the study plan's settings
now ask for the level for the whole set, since Powerkit adjusts it, and a
level that looks already divided by the number of tests is flagged.
