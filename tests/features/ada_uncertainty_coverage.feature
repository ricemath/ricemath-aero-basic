Feature: Every C uncertainty form has an Ada form or a technical reason
  Scenario: Each C uncertain form has an Ada form or a reason
    Given the C headers in capi/include/ and the ada/ directory
    When the coverage test runs
    Then the coverage tool prints no function that is missing from ada/

  Scenario: A removed form makes the check fail
    Given a temporary copy of ada/ from which one uncertainty form is removed
    When the coverage check runs on the copy
    Then it fails and its message gives the name of the removed function

  Scenario: An old entry is refused
    Given a short list with an entry for a function that has an Ada form or is not in the C header
    When the coverage check reads the list
    Then it fails and gives the name of the entry

  Scenario: The gate runs the coverage test
    Given the tools/gate.sh file
    When the gate steps are examined
    Then the gate runs tests/test_bdd_ada_uncertainty_coverage.py and a failure of that test gives a gate exit code that is not 0

  Scenario: A reason that is not technical is refused
    Given a short list with an entry that has no reason or the reason "Not written yet"
    When the coverage check reads the list
    Then it refuses the entry
