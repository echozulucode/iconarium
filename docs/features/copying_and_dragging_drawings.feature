@desktop
Feature: Copying and dragging drawings
  As a person reusing icons and diagrams
  I want to copy or drag them out of the gallery
  So that I can use them in other programs

  @unvalidated
  Scenario: Copying one drawing keeps it unchanged
    Given one drawing is selected
    When the user copies it
    Then the copied SVG is identical to the original

  @unvalidated
  Scenario: A small icon is copied as a usable picture
    Given a very small icon is selected
    When the user copies it as a PNG
    Then the picture is enlarged to a usable size

  @unvalidated
  Scenario: Copying several drawings copies the files and their paths
    Given several drawings are selected
    When the user copies them
    Then the drawings can be pasted into a folder
      And their full paths can be pasted as text

  @unvalidated
  Scenario: Copying only the paths of several drawings
    Given several drawings are selected
    When the user copies their paths
    Then only the full path of each selected drawing is copied

  @unvalidated
  Scenario: Dragging one selected drawing takes the whole selection
    Given several drawings are selected
    When the user drags one of them to a folder
    Then all the selected drawings are copied to the folder

  @unvalidated
  Scenario: Dragging never moves the originals
    Given one drawing is selected
    When the user drags it to another folder
    Then the drawing arrives in that folder
      And the original stays in the library
