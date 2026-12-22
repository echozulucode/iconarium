@desktop
Feature: Searching by name and path
  As a person with a large library
  I want to search by file name and folder
  So that I can find a drawing I partly remember

  Scenario: Every word must match
    Given a library with "ethernet-switch.svg" and "ethernet-cable.svg"
    When the user searches for "Ethernet Switch"
    Then only "ethernet-switch.svg" is found

  Scenario: A word can be excluded
    Given a library with "pump.svg" and "pump-legacy.svg"
    When the user searches for "pump -legacy"
    Then only "pump.svg" is found

  Scenario: A pattern limits results to a folder
    Given a library with "network/core-switch.svg" and "power/light-switch.svg"
    When the user searches for "network/*switch*.svg"
    Then only "network/core-switch.svg" is found

  Scenario: A regular expression finds numbered files
    Given a library with "valve-12.svg" and "valve-main.svg"
    When the user searches for "re:^valve-\d+"
    Then only "valve-12.svg" is found

  Scenario: An invalid regular expression is explained
    Given a library is open
    When the user searches with an invalid regular expression
    Then the search box reports that the expression is invalid

  @unvalidated
  Scenario: A search without matches offers help
    Given a library with no drawing about "submarine"
    When the user searches for "submarine"
    Then the user is told that nothing matches
      And examples of other searches are offered

  @known-issue @issue-12
  Scenario: Accented names match however the accent is stored
    Given a drawing named "café.svg" whose accent is stored as a separate character
    When the user types "café" with a single accented letter
    Then "café.svg" is found
