namespace: random_users
flow:
  name: get_current_weather
  inputs:
    - city
  workflow:
    - http_client_get_1:
        do:
          io.cloudslang.base.http.v2_0.http_client_get:
            - url: '${"https://api.open-meteo.com/v1/forecast?"+city+"&current_weather=true"}'
        publish:
          - temperature: '${cs_json_query(return_result,"$.current_weather.temperature")}'
          - windspeed: '${cs_json_query(return_result,"$.current_weather.windspeed")}'
          - winddirection: '${cs_json_query(return_result,"$.current_weather.winddirection")}'
          - weathercode: '${cs_json_query(return_result,"$.current_weather.weathercode")}'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  outputs:
    - temperature: "${temperature.strip('[').strip(']').strip('\"')}"
    - windspeed: "${windspeed.strip('[').strip(']').strip('\"')}"
    - winddirection: "${winddirection.strip('[').strip(']').strip('\"')}"
    - weathercode: "${weathercode.strip('[').strip(']').strip('\"')}"
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      http_client_get_1:
        x: 80
        'y': 120
        navigate:
          c5fc51f7-7f31-e488-3b63-172cc69a4f4f:
            targetId: 81234978-f454-dea9-8696-e98b76db92ac
            port: SUCCESS
    results:
      SUCCESS:
        81234978-f454-dea9-8696-e98b76db92ac:
          x: 320
          'y': 200

