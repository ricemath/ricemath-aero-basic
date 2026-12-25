Feature: The first half of the missing Ada uncertainty forms
  Scenario: The first half has Ada forms
    Given the list of missing names that the tool printed before the Ada work
    When the tool runs after the work
    Then the first half, rounded up, is not in the output, except names with a technical reason

  Scenario: New forms agree with the reference data
    Given the reference rows for each new form
    When the Ada test program evaluates them
    Then the value, the standard deviation, the gradient and the note agree

  Scenario: The uncertain value has the bits of the plain value
    Given the same input values for each new form
    When the plain call and the uncertain call run
    Then the two values have the same bits

  Scenario: Correlated, seam and near-limit cases agree with the core
    Given a correlated case, a seam case and a near-limit case
    When the Ada test program evaluates them
    Then the variance includes the correlation terms and the notes agree
