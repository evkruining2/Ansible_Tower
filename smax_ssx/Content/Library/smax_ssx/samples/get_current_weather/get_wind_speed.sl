namespace: smax_ssx.samples.get_current_weather
operation:
  name: get_wind_speed
  inputs:
    - wind_speed
  python_action:
    use_jython: false
    script: "def execute(wind_speed):\n    speed = float(wind_speed)\n    if speed < 0.0:\n        raise ValueError(\"wind_speed cannot be negative\")\n\n    for limit, force, description in BEAUFORT_SCALE_KMH:\n        if speed < limit:\n            return {\"force\": force, \"description\": description}\n\n    return {\"force\": \"12\", \"description\": \"Hurricane-force\"}\n    \n    \nBEAUFORT_SCALE_KMH = [\n    (1.0, \"0\", \"Calm\"),\n    (5.5, \"1\", \"Light air\"),\n    (11.5, \"2\", \"Light breeze\"),\n    (19.5, \"3\", \"Gentle breeze\"),\n    (28.5, \"4\", \"Moderate breeze\"),\n    (38.5, \"5\", \"Fresh breeze\"),\n    (49.5, \"6\", \"Strong breeze\"),\n    (61.5, \"7\", \"Near gale / High wind\"),\n    (74.5, \"8\", \"Gale\"),\n    (88.5, \"9\", \"Strong / Severe gale\"),\n    (102.5, \"10\", \"Storm\"),\n    (117.5, \"11\", \"Violent storm\"),\n]"
  outputs:
    - force
    - description
  results:
    - SUCCESS
