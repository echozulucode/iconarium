@desktop @windows @issue-16
Feature: Using drawings in Office and diagram editors
  As a person writing documents or drawing diagrams
  I want drawings to arrive as sharp graphics
  So that I can use them without converting them first

  @unvalidated
  Scenario Outline: A copied drawing is pasted as a vector graphic
    Given the user has copied a drawing as SVG
    When the user pastes it into <program>
    Then the drawing appears in <program> as a vector graphic

    Examples:
      | program    |
      | PowerPoint |
      | Word       |
      | Visio      |

  @unvalidated
  Scenario: A copied drawing can be pasted into draw.io
    Given the user has copied a drawing as SVG
    When the user pastes it into draw.io
    Then the drawing appears in the diagram

  @unvalidated
  Scenario: A pasted region shows only the region
    Given the user has copied a region of a diagram as SVG
    When the user pastes it into PowerPoint
    Then only the selected region is visible
      And the background is transparent

  @unvalidated
  Scenario: Text in a pasted region can be edited
    Given a region with the label "Pump A" has been pasted into PowerPoint
    When the user converts the graphic to shapes
    Then the label "Pump A" can be edited as text

  @unvalidated
  Scenario Outline: A drawing can be dropped into another program
    Given one drawing is selected
    When the user drags it into <program>
    Then the drawing appears in <program>

    Examples:
      | program    |
      | PowerPoint |
      | Visio      |
      | draw.io    |
