@desktop
Feature: Searching inside drawings
  As a person looking for a diagram
  I want to search the text inside drawings
  So that I can find one whose file name says nothing useful

  Scenario: A label inside a drawing is found
    Given the drawing "sheet-04.svg" contains the label "Motor Controller"
    When the user searches for "motor controller"
    Then "sheet-04.svg" is found

  Scenario: A result shows why it matched
    Given the drawing "sheet-04.svg" contains the label "Motor Controller"
    When the user searches for "motor controller"
    Then the result for "sheet-04.svg" quotes the matching text

  Scenario: Name matches come before content matches
    Given the drawing "ethernet.svg"
      And the drawing "overview.svg" contains the label "Ethernet"
    When the user searches for "ethernet"
    Then "ethernet.svg" is listed before "overview.svg"

  Scenario: Names can be searched before contents have been read
    Given a library whose drawings are listed but not yet analyzed
    When the user searches for part of a file name
    Then the matching drawings are found

  Scenario: A drawing with a great deal of text can still be found by its content
    Given a drawing with too much text to preview
    When the user searches for a word near the start of that text
    Then the drawing is found
