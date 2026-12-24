Feature: Python accepts uncertain numbers
  Scenario: Plain Python calls remain unchanged
    Given the plain Python API and valid numbers
    When every in-scope function runs
    Then results, types and errors equal the plain results and no uncertain module is needed

  Scenario: Python propagates measured inputs
    Given an offline test object with nominal and std_dev
    When each argument position receives it alone or mixed with plain numbers
    Then each output uses the caller's arithmetic and agrees with tests/data/uncertain_reference.tsv

  Scenario: Python preserves correlations across calls
    Given shared uncertain inputs and a type that exposes covariance
    When two calls using the same input are subtracted
    Then the difference has the combined derivative's standard deviation, zero for identical calls

  Scenario: Python rejects invalid measured inputs
    Given negative, infinite or NaN std_dev, out-of-range nominal values and batch elements
    When Python calls the affected functions
    Then std_dev errors, binding errors with the input name and a TypeError are raised

  Scenario: Python reports limits and corners
    Given an input whose two-standard-deviation interval leaves its range
    When Python propagates the input
    Then NearLimitWarning names the input and the full result is returned

  Scenario: Python reports unavailable outputs
    Given a C-reported jump or propagation failure
    When Python constructs the result
    Then unavailable fields are None with reasons, or the binding error is raised

  Scenario: Python exposes plain and uncertain overloads
    Given the Python type stub
    When its overloads are inspected
    Then the plain signature is first and the uncertain overload follows

  Scenario: Python changes respect execution guardrails
    Given the Python changes
    When the new tests run
    Then they finish in under one minute
