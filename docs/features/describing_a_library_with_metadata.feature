@cli
Feature: Describing a library with metadata
  As a person who maintains a shared library
  I want to keep titles and tags in the library folder
  So that everyone who uses the folder can find icons by meaning

  Scenario: A tagged icon can be found by its tag
    Given a person icon without tags
    When the user tags the icon as "stakeholder" from the command line
    Then a command-line search for the tag "stakeholder" finds the icon

  Scenario: A folder's tags apply to everything below it
    Given the library's metadata tags the "network" folder as "infrastructure"
      And the folder "network/switches" contains a switch icon
    When the user searches for the tag "infrastructure" from the command line
    Then the switch icon is found

  Scenario: A hand-written metadata file is backed up before it changes
    Given a metadata file with the user's own comments
    When the user adds a tag from the command line
    Then the new tag is in the metadata file
      And a copy of the earlier file is kept

  Scenario: Metadata in a newer format is not overwritten
    Given a metadata file written in a newer format
    When the user tries to add a tag from the command line
    Then the change is refused
      And the metadata file is unchanged
