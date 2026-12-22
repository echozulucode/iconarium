@desktop @security
Feature: Handling linked images safely
  As a person opening drawings from other people
  I want linked images to load only from beside the drawing
  So that a drawing cannot reach other files or servers

  Scenario: An image stored with the drawing appears in the preview
    Given a drawing that links to an image in its own folder
    When the drawing's preview is made
    Then the preview includes the linked image

  Scenario Outline: An image stored elsewhere is left out of the preview
    Given a drawing that links to an image <location>
    When the drawing's preview is made
    Then the preview is made without that image
      And the image is not requested

    Examples:
      | location                     |
      | on a web server              |
      | on a network share           |
      | outside the drawing's folder |

  @issue-13
  Scenario: A linked SVG file is left out of the preview
    Given a drawing that links to another SVG file in its own folder
    When the drawing's preview is made
    Then the preview is made without the linked SVG file
