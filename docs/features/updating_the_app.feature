@desktop @windows
Feature: Updating the app
  As a person who uses the app regularly
  I want to hear about new versions and install them easily
  So that I stay up to date without searching for downloads

  @unvalidated
  Scenario: A new version is offered
    Given a newer version has been published
    When the user starts the app
    Then the new version is offered to the user

  @unvalidated
  Scenario: The user installs a new version
    Given a new version has been downloaded
    When the user chooses to restart into it
    Then the app restarts in the new version

  Scenario: Working offline causes no interruption
    Given the computer is offline
    When the user starts the app
    Then the app is ready to use
      And no error message interrupts the user

  @security @unvalidated
  Scenario: An update that was tampered with is rejected
    Given a downloaded update whose signature is not valid
    When the app checks the update
    Then the update is not installed
