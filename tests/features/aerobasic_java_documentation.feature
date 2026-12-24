Feature: Java documentation of uncertainty calls
  Scenario: Plain calls come first
    Given java/README.md
    When the documentation test reads the examples in order
    Then the plain example comes first without uncertainty terms and a later section shows both calls and states plain calls do not change

  Scenario: Run documented calls
    Given the documented Java examples
    When they compile and run against the binding offline
    Then plain and measured calls give bit-identical nominal values and expose uncertainty through the measured result

  Scenario: Verify Java scope coverage
    Given docs/uncertainty-scope.md and the Java API
    When coverage is checked
    Then every in-scope method has a plain call, a Measured overload and a Propagate entry point

  Scenario: Validate generated sources and pages
    Given the completed documentation
    When tools/check_pages.py runs
    Then the page checks pass

  Scenario: Verify combined change limits
    Given the combined changes
    When the scope checks run
    Then no build machine is named in the Java sources
