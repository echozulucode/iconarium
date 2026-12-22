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

  @unvalidated
  Scenario: The last library's folder is gone at the next start
    Given the folder of the last library is no longer available
    When the user starts the app
    Then the app starts without an open library
      And the user is invited to choose a folder

  @unvalidated
  Scenario: A folder without drawings says so
    Given a folder that contains no SVG files
    When the user opens the folder as a library
    Then the user is told that the folder has no SVG files

  Scenario: Switching libraries shows only the new library's drawings
    Given the "Network icons" library is still being read
    When the user opens the "Pump diagrams" library
    Then only drawings from "Pump diagrams" are shown
