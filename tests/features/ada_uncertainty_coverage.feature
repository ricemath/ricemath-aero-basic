Feature: Every C uncertainty form has an Ada form or a technical reason
  Scenario: Each C uncertain form has an Ada form or a reason
    Given the C headers in capi/include/ and the ada/ directory
    When the coverage test runs
    Then the coverage tool prints no function that is missing from ada/

  Scenario: A reason that is not technical is refused
    Given a short list with an entry that has no reason or the reason "Not written yet"
    When the coverage check reads the list
    Then it refuses the entry
