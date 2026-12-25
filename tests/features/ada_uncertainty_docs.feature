Feature: The Ada user page shows the uncertainty forms
  Scenario: The user page shows the uncertainty forms
    Given the user page docs/ada.md
    When the test compares it with the functions that have an Ada uncertainty form
    Then the page names each function and has one example of a plain call and one example with an uncertainty
