Feature: 100 Green Bottles

Scenario: Should fall from the wall

  Given 100 green bottles are standing on the wall
  When 1 green bottle accidentally falls
  Then there are 99 green bottles standing on the wall

Scenario: [falling] of [before] bottles fall

  Given [before] green bottles are standing on the wall
  When [falling] green bottles accidentally fall
  Then there are [after] green bottles standing on the wall

Where:

  before | falling | after
  10     | 3       | 7
  2      | 5       | 0

Rule: Broken bottles stay broken

  @pending
  Scenario: Sweeping up

    Given 1 green bottle is standing on the wall
    When someone sweeps the floor
