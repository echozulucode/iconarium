@desktop
Feature: Handling problem files
  As a person opening folders of mixed quality
  I want bad files to be marked and set aside
  So that they never stop me from using the rest

  Scenario: A file that is too large or complex is listed without a preview
    Given a library contains a drawing that is too complex to draw safely
    When the user browses to that drawing
    Then the drawing is listed
      And it is marked as exceeding the rendering limit

  Scenario: A file without a preview can still be located
    Given a drawing that is marked as exceeding the rendering limit
    When the user copies its path
    Then the full path of the drawing is copied

  @unvalidated
  Scenario: A file without a preview can still be found by name
    Given a drawing that is marked as exceeding the rendering limit
    When the user searches for part of its file name
    Then the drawing is found

  @unvalidated
  Scenario: The text inside a file that is too large to read is not searchable
    Given a drawing that is too large to be read in full
    When the user searches for a word that appears only inside that drawing
    Then the drawing is not found

  Scenario: A file that exceeds the limit does not open in the viewer
    Given a drawing that is marked as exceeding the rendering limit
    When the user tries to view it
    Then the viewer does not open

  Scenario: A broken file is marked as unreadable
    Given a library contains a file that is not valid SVG
    When the user browses to that file
    Then the file is listed
      And it is marked as unreadable

  Scenario: One bad file does not affect the others
    Given a folder contains broken files among good drawings
    When the user opens the folder as a library
    Then the good drawings are shown with previews

  @issue-13 @unvalidated
  Scenario: A readable file that cannot be drawn is marked
    Given a drawing that can be read but not drawn
    When the user browses to that drawing
    Then the drawing is listed
      And it is marked as having no thumbnail
