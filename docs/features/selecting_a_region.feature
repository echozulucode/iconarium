@desktop
Feature: Selecting a region
  As a person who needs one part of a diagram
  I want to mark that part
  So that I can take it without the rest

  Background:
    Given a diagram is open

  Scenario: Marking part of a diagram
    When the user marks an area around the pump
    Then the area around the pump is selected

  Scenario: The region stays on the same content while zooming
    Given a region is selected around the pump
    When the user zooms in
    Then the region still surrounds the pump

  Scenario: The region can be adjusted
    Given a region is selected around the pump
    When the user extends the region to include the valve
    Then the region contains the pump
      And the region contains the valve

  Scenario: The region cannot leave the diagram
    When the user marks an area that runs past the edge of the diagram
    Then the region ends at the edge of the diagram

  @unvalidated
  Scenario: The whole diagram can be selected
    When the user selects the whole diagram
    Then the region covers the whole diagram
