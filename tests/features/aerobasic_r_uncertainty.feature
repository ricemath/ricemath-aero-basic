Feature: R accepts uncertain numbers
  Scenario: Plain R calls remain unchanged
    Given the plain R API and valid numbers
    When every in-scope function runs
    Then results, types and errors equal the plain results and Imports gains no dependency

  Scenario: R propagates measured inputs
    Given an offline S3 test object with nominal and std_dev
    When each argument position receives it alone or mixed with plain numbers
    Then each output uses the caller's arithmetic and agrees with tests/data/uncertain_reference.tsv

  Scenario: R preserves correlations across calls
    Given shared uncertain inputs and a class that exposes covariance
    When two calls using the same input are subtracted
    Then the difference has the combined derivative's standard deviation, zero for identical calls

  Scenario: R rejects invalid measured inputs
    Given negative, infinite or NaN std_dev, out-of-range nominal values and batch elements
    When R calls the affected functions
    Then std_dev errors, binding errors with the input name and a type error are raised

  Scenario: R reports limits and corners
    Given an input whose two-standard-deviation interval leaves its range
    When R propagates the input
    Then a near_limit warning names the input and the full result is returned

  Scenario: R reports unavailable outputs
    Given a C-reported jump or propagation failure
    When R constructs the result
    Then unavailable fields are NA with reasons, or the binding error is raised

  Scenario: R changes respect execution guardrails
    Given the R changes
    When the new tests run
    Then they finish in under one minute
