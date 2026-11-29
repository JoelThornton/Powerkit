# The log-rank test from a hazard ratio (input-screen review of 28
# November 2026, I-12): group 1's proportion with the event and the hazard
# ratio give group 2's under proportional hazards (Machin et al., 2009,
# Equation 8.4), and the test is then planned as from the two proportions.

hr_spec <- function(p_event1, hazard_ratio, goal = NULL) {
  spec <- example_spec("survival_log_rank")
  spec$population$p_event <- NULL
  spec$population$from_hazard_ratio <- list(p_event1 = p_event1, hazard_ratio = hazard_ratio)
  if (!is.null(goal)) spec$goal <- goal
  spec
}

test_that("Machin et al.'s Example 8.2: 25% event-free and a hazard ratio of 0.5 give 50% event-free (published)", {
  # Machin, Campbell, Tan and Tan (2009), Example 8.2, p. 91: pi1 = 0.25,
  # HR = 0.5, so pi2 = exp(0.5 log 0.25) = 0.50. In proportions with the
  # event: 0.75 and 0.5.
  expect_equal(log_rank_p2_from_hr(0.75, 0.5), 0.5)
  spec <- validate_spec(hr_spec(0.75, 0.5))
  expect_equal(unlist(spec$population$p_event), c(0.75, 0.5))
})

test_that("a hazard ratio plans the same test as the proportions it gives, and is recorded and cited", {
  by_hr <- run_spec(validate_spec(hr_spec(0.3, 0.6)))
  p2 <- 1 - 0.7^0.6
  by_p <- example_spec("survival_log_rank")
  by_p$population$p_event <- list(0.3, p2)
  expect_equal(by_hr$curve$power, run_spec(validate_spec(by_p))$curve$power)
  expect_equal(by_hr$hazard_ratio_conversion$p_event2, p2)
  # The hazard ratio the backend reads back from the two proportions is
  # the one entered.
  expect_equal(survival_inputs(validate_spec(hr_spec(0.3, 0.6)))$hazard_ratio, 0.6)
  expect_match(gsub("\\s+", " ", export_citations(by_hr)), "Sample Size Tables for Clinical Studies", fixed = TRUE)
  expect_true(any(grepl("Machin et al., 2009, Equation 8.4", export_script(validate_spec(hr_spec(0.3, 0.6)), by_hr), fixed = TRUE)))
})

test_that("the screen line shows group 2's proportion, and impossible values are refused", {
  derived <- implied_effect_size(hr_spec(0.75, 0.5))
  expect_equal(derived$items[[1]]$value, 0.5)
  expect_error(validate_spec(hr_spec(0.75, 0)), "hazard ratio must be a number above 0")
  expect_error(validate_spec(hr_spec(1.2, 0.5)), "between 0 and 1")
})

test_that("group 1's proportion can come from population > p_event, as the input screen gives it", {
  spec <- example_spec("survival_log_rank")
  spec$population$p_event <- list(0.75)
  spec$population$from_hazard_ratio <- list(hazard_ratio = 0.5)
  expect_equal(unlist(validate_spec(spec)$population$p_event), c(0.75, 0.5))
  expect_equal(implied_effect_size(spec)$items[[1]]$value, 0.5)
})
