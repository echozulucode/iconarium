@desktop
Feature: Selecting drawings
  As a person collecting several drawings
  I want to select them the way I select files
  So that I can act on all of them together

  Background:
    Given a library is open

  Scenario: Selecting a range
    Given one drawing is selected
    When the user extends the selection to a later drawing
    Then every drawing between the two is selected

  Scenario: Adding one drawing to the selection
    Given one drawing is selected
    When the user adds a second drawing to the selection
    Then both drawings are selected

  Scenario: Selecting everything selects only the search results
    Given a search shows some of the library's drawings
    When the user selects all
    Then only the drawings in the search results are selected

  Scenario: A new search drops drawings that are no longer shown
    Given several drawings are selected
    When the user searches for something that matches only one of them
    Then only that drawing stays selected

  Scenario: The selection can be cleared
    Given several drawings are selected
    When the user clears the selection
    Then no drawing is selected
