@desktop
Feature: Opening a library
  As a person who keeps SVG drawings in folders
  I want to open a folder and see its drawings right away
  So that I can start looking without waiting

  Scenario: A new library can be browsed while it is still being read
    Given a folder with many drawings that has never been opened
    When the user opens the folder as a library
    Then drawings appear before the whole folder has been read
      And the user can scroll through the drawings found so far

  Scenario: The app starts without a library
    Given no library has ever been opened
    When the user starts the app
    Then the user is invited to choose a folder

  Scenario: The last library returns at the next start
    Given the user closed the app with a library open
    When the user starts the app again
    Then the drawings from that library are shown
      And changes made while the app was closed are picked up

  Scenario: The last library's folder is missing at the next start
    Given the folder of the last library can't be found
    When the user starts the app
    Then the user is told which folder is missing
      And the user can try again or choose another folder

  Scenario: The last library's folder can't be read at the next start
    Given the user no longer has access to the folder of the last library
    When the user starts the app
    Then the user is told why the folder can't be opened

  @unvalidated
  Scenario: A missing folder opens once it is available again
    Given the user has been told that the last library's folder is missing
      And the folder has become available again
    When the user tries again
    Then the drawings from that library are shown

  Scenario: A slow drive does not hold up the user
    Given the last library is on a drive that is slow to answer
    When the user starts the app
    Then the user is told that the app is looking for the folder
      And the user can choose another folder

  @unvalidated
  Scenario: A folder without drawings says so
    Given a folder that contains no SVG files
    When the user opens the folder as a library
    Then the user is told that the folder has no SVG files

  Scenario: Switching libraries shows only the new library's drawings
    Given the "Network icons" library is still being read
    When the user opens the "Pump diagrams" library
    Then only drawings from "Pump diagrams" are shown
