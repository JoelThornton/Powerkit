## 2026-12-02 · Several tests: ask the claim, name the correction, plan at its strictest level

The input screen's question "How many tests does your conclusion rest on?"
starts with no answer, as the significance level does: whether a
conclusion rests on one test or several is the researcher's to say, and a
preselected "One test" let a study of several confirmatory tests go
uncorrected without the question being read.

When the claim is corrected ("several claims from a related group,
corrected as a group", or "any of several"), the researcher names the
method they will report: Holm's (marked recommended, because it controls
the same familywise error as Bonferroni's under any dependence and never
has less power), Bonferroni's, Holm-Šidák, Šidák's, Hochberg's, or
Benjamini and Hochberg's false discovery rate (Benjamini & Hochberg,
1995). A single test's power under a stepwise method depends on the other
tests' p-values, which are unknown when planning, so each test is planned
at the strictest level its method can apply to it: alpha / k for
Bonferroni's, Holm's, Hochberg's and the false discovery rate (each
rejects any p-value at or below alpha / k), and 1 - (1 - alpha)^(1/k) for
Šidák's and Holm-Šidák. The power shown is therefore a lower bound under
the stepwise methods, and the result and write-up say so. The false
discovery rate is offered with a note that it controls a different error,
suited to exploratory screening rather than a conclusion that one false
positive would undermine. Planning a stepwise method's actual power needs
all the tests simulated together; whole-study simulation, which uses
Bonferroni's level, is where that would be added.

Study plans and whole-study simulation gain the "corrected as a group"
claim, so the choice offered on a single input screen is also available
for a plan. The significance level's prompt and the study plan's settings
now ask for the level for the whole set, since Powerkit adjusts it, and a
level that looks already divided by the number of tests is flagged.
