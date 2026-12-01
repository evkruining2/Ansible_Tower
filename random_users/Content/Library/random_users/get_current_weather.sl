namespace: random_users
flow:
  name: get_current_weather
  inputs:
    - city:
        prompt:
          type: multi-choice
          message: Please select the city
          options: 'Amsterdam, Brussels, Paris, London, Berlin, Madrid, Rome'
          delimiter: ','
  workflow:
    - http_client_get:
        do:
          io.cloudslang.base.http.v2_0.http_client_get:
            - url: '${"https://api.latlng.work/api?q="+city+"&limit=1"}'
            - trust_all_roots: 'true'
            - hostname_verifier: 'false'
        publish:
          - lat: '${cs_json_query(return_result,"$..geometry.coordinates")}'
          - longitude: '${cs_extract_number(lat,1)}'
          - latitude: '${cs_extract_number(lat,2)}'
          - cty: '${cs_json_query(return_result,"$.features..name")}'
        navigate:
          - SUCCESS: http_client_get_1
          - FAILURE: on_failure
    - http_client_get_1:
        do:
          io.cloudslang.base.http.v2_0.http_client_get:
            - url: '${"https://api.open-meteo.com/v1/forecast?latitude="+latitude+"&longitude="+longitude+"&current_weather=true"}'
            - trust_all_roots: 'true'
            - hostname_verifier: 'false'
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
    - longitude: '${longitude}'
    - latitude: '${latitude}'
    - cty: "${cty.strip('[').strip(']').strip('\"')}"
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      http_client_get_1:
        x: 120
        'y': 280
        navigate:
          c5fc51f7-7f31-e488-3b63-172cc69a4f4f:
            targetId: 81234978-f454-dea9-8696-e98b76db92ac
            port: SUCCESS
      http_client_get:
        x: 160
        'y': 120
    results:
      SUCCESS:
        81234978-f454-dea9-8696-e98b76db92ac:
          x: 400
          'y': 280
