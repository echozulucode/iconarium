@desktop
Feature: Keeping a library up to date
  As a person whose drawings change while they work
  I want the open library to follow the folder
  So that I never have to refresh it by hand

  Background:
    Given a library is open

  Scenario: A new drawing appears
    When a drawing is added to the library folder
    Then the drawing appears in the library
      And the user can find it by name

  Scenario: An edited drawing is shown in its new form
    Given a drawing in the library has been previewed
    When another program changes that drawing
    Then its preview shows the new content

  Scenario: A deleted drawing disappears
    When a drawing is deleted from the library folder
    Then the drawing is no longer listed

  Scenario: Many files arrive at once
    When a large batch of drawings is copied into the library folder
    Then every new drawing appears in the library

  Scenario: Hidden files stay out of the library
    When a drawing is added to a hidden folder inside the library
    Then the drawing is not listed
