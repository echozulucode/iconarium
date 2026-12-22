@desktop
Feature: Viewing a drawing
  As a person checking a large diagram
  I want to open it and move around in it
  So that I can read the part I need

  Scenario: Opening a drawing shows all of it
    Given a library contains a large diagram
    When the user opens the diagram
    Then the whole diagram is visible

  Scenario: Zooming keeps the point of interest in place
    Given a diagram is open
    When the user zooms in on a label
    Then the label stays under the pointer
      And the label is larger

  Scenario: The overview moves the view
    Given the user has zoomed in on part of a diagram
    When the user picks another area in the overview
    Then that area is shown

  @unvalidated
  Scenario: The viewer background does not change the output
    Given a drawing with a transparent background is open on a dark background
    When the user copies the drawing as a PNG
    Then the copied picture has a transparent background

  @unvalidated
  Scenario: Scripts inside a drawing do not run
    Given a drawing that contains a script
    When the user opens the drawing
    Then the drawing is shown
      But the script does not run
