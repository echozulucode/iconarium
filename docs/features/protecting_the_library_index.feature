@desktop
Feature: Protecting the library index
  As a person who has set up the app and its libraries
  I want my index kept safe when it can't be opened
  So that I don't lose my settings and recent folders

  Scenario: An index from a newer version is left alone
    Given the library index was made by a newer version of the app
    When the user starts the app
    Then the user is asked to install the latest version
      And the library index is unchanged

  Scenario: An index that another program is blocking is left alone
    Given another program is blocking the library index
    When the user starts the app
    Then the user is told why the app can't start
      And the library index is unchanged

  Scenario: A damaged index is replaced and kept as a backup
    Given the library index is damaged
    When the user starts the app
    Then the app starts with a new library index
      And the damaged index is kept as a backup
