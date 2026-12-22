@cli
Feature: Finding icons from the command line
  As a person who works in a terminal
  I want to search and export icons with commands
  So that I can use them in scripts

  Scenario: A search covers every library
    Given two libraries that each contain a router icon
    When the user searches for "router" from the command line
    Then the router icons from both libraries are listed

  Scenario: A search can be limited to one library
    Given two libraries that each contain a router icon
    When the user searches only the first library for "router"
    Then only the router icon from the first library is listed

  Scenario: A script can tell an empty result from an error
    Given no library contains a "submarine" icon
    When a script searches for "submarine"
    Then the command reports that nothing was found
      And the script can distinguish this result from an error

  Scenario: Several candidates can be compared in one picture
    Given a search has listed several icons
    When the user asks for a preview of those icons
    Then one picture showing all of them is created

  Scenario Outline: An icon is exported in the chosen format
    Given a library contains a router icon
    When the user exports the icon as <format>
    Then the chosen folder contains the icon as <format>

    Examples:
      | format |
      | SVG    |
      | PNG    |

  Scenario: An export does not replace an existing file
    Given the chosen folder already contains a file with the icon's name
    When the user exports the icon to that folder
    Then the existing file is unchanged
      And the icon is reported as skipped

  Scenario: The command line explains that no library has been opened
    Given no library has ever been opened in the app
    When the user searches from the command line
    Then the user is told to open a library in the app first
