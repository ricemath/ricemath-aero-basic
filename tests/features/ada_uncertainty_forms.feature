Feature: Ada uncertainty forms of the first group (Joukowski, Naca4 camber and maximum, Naca5)
  Scenario: Each Ada uncertainty form agrees with the reference data
    Given each Ada uncertainty form that the first group writes
    When the Ada test program runs the form
    Then the value has the bits of the plain call and the gradient agrees with a central difference of the plain call

  Scenario: The plain call does not change
    Given the plain Ada call of each function that the group changes
    When the plain-call test runs it
    Then its signature, result bits and errors are the same as before the change

  Scenario: Correlated, seam and near-limit cases agree
    Given a correlated case, a seam case and a near-limit case for each form
    When the Ada test program evaluates them
    Then the variance has the correlation terms, the seam rule holds and the notes agree

  Scenario: The first group is not in the missing list
    Given the first 7 names that the coverage tool printed before the change
    When the tool runs after the change
    Then none of the 7 names is printed and none is in a short list

  Scenario: The second group is not in the missing list
    Given the 7 names that the coverage tool printed before the second group
    When the tool runs after the change
    Then none of the 7 names is printed and none is in a short list
