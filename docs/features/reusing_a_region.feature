@desktop
Feature: Reusing a region
  As a person writing a document
  I want to copy, save or drag part of a diagram
  So that I can use it without redrawing it

  Background:
    Given a diagram is open
      And a region is selected around the pump

  Scenario: An SVG copy shows only the region
    When the user copies the region as SVG
    Then the copied drawing shows the pump
      But nothing outside the region is visible in it

  Scenario: Text in an SVG copy stays text
    Given the region contains the label "Pump A"
    When the user copies the region as SVG
    Then "Pump A" is still text in the copied drawing

  Scenario Outline: A PNG copy has the chosen background
    When the user copies the region as a PNG with a <background> background
    Then the copied picture has a <background> background

    Examples:
      | background  |
      | transparent |
      | white       |

  @unvalidated
  Scenario: Saving a region leaves the original untouched
    When the user saves the region as a new drawing
    Then the new file contains the region
      And the original diagram is unchanged

  @unvalidated
  Scenario: A region cannot be saved over its own diagram
    When the user tries to save the region over the original diagram
    Then the save is refused
      And the original diagram is unchanged

  @unvalidated
  Scenario: Dragging a region hands over only that part
    When the user drags the region to a folder
    Then a drawing of the region is created in the folder

  @known-issue @issue-11
  Scenario: A diagram that is transformed as a whole is cropped in the right place
    Given the diagram applies a transform to its outermost element
    When the user copies the region as SVG
    Then the copied drawing shows the pump
