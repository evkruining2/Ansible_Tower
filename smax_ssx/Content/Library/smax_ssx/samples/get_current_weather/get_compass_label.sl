namespace: smax_ssx.samples.get_current_weather
operation:
  name: get_compass_label
  inputs:
    - wind_direction
  python_action:
    use_jython: false
    script: |-
      # do not remove the execute function
      def execute(wind_direction):
          directions = [
              "North",
              "North-Northeast",
              "Northeast",
              "East-Northeast",
              "East",
              "East-Southeast",
              "Southeast",
              "South-Southeast",
              "South",
              "South-Southwest",
              "Southwest",
              "West-Southwest",
              "West",
              "West-Northwest",
              "Northwest",
              "North-Northwest",
          ]
          degrees = float(wind_direction)
          index = int((((degrees % 360.0) + 11.25) % 360.0) // 22.5)
          label = directions[index]
          return {"label": label}
  outputs:
    - label
  results:
    - SUCCESS
