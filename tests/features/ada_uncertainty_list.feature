Feature: The Ada uncertainty coverage list
  Scenario: A missing function is listed once
    Given a header directory with one function that has a _u form and its _f32 form
    And an ada directory without that function
    When tools/ada_uncertainty_coverage.py runs on them
    Then it prints that function name exactly one time

  Scenario: A name in a comment is not a form
    Given a header directory with a function that has a _propagate form
    And an Ada spec that has the function name only in a comment
    When the tool runs
    Then it prints the function as missing
