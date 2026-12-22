@mcp
Feature: Connecting an AI assistant
  As a person who works with an AI assistant
  I want it to find icons in my libraries
  So that I can ask for an icon without giving it control of my files

  Scenario: The assistant can only read by default
    Given the user has granted the assistant no write permission
    When the assistant asks what it can do
    Then searching is offered
      And previewing is offered
      But exporting is not offered
      And tagging is not offered

  Scenario: The assistant finds an icon
    Given a library contains a router icon
    When the assistant searches for "router"
    Then the assistant receives the icon's name
      And the assistant receives the icon's location

  Scenario: The assistant looks at candidates before choosing
    Given the assistant has found several icons
    When the assistant asks for a preview of them
    Then the assistant receives one picture showing the icons

  Scenario: The assistant exports to a permitted folder
    Given the user has permitted the assistant to export to the "project icons" folder
    When the assistant exports an icon to that folder
    Then the icon is in the "project icons" folder

  @security
  Scenario: The assistant cannot export anywhere else
    Given the user has permitted the assistant to export to the "project icons" folder
    When the assistant tries to export an icon to another folder
    Then the export is refused
      And no file is written

  Scenario: The assistant adds a tag when permitted
    Given the user has permitted the assistant to change tags
    When the assistant tags a person icon as "stakeholder"
    Then a search for the tag "stakeholder" finds the icon
