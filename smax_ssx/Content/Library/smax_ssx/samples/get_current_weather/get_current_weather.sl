namespace: smax_ssx.samples.get_current_weather
flow:
  name: get_current_weather
  inputs:
    - city
  workflow:
    - get_lat_and_long_for_selected_city:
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
          - SUCCESS: query_openmeteo_for_current_weather
          - FAILURE: on_failure
    - query_openmeteo_for_current_weather:
        do:
          io.cloudslang.base.http.v2_0.http_client_get:
            - url: '${"https://api.open-meteo.com/v1/forecast?latitude="+latitude+"&longitude="+longitude+"&current_weather=true"}'
            - trust_all_roots: 'true'
            - hostname_verifier: 'false'
            - wc_lookup: |-
                ${{
                  "0": "Clear sky",
                  "1": "Mainly clear",
                  "2": "Partly cloudy",
                  "3": "Overcast",
                  "45": "Fog",
                  "48": "Depositing rime fog",
                  "51": "Light drizzle",
                  "53": "Moderate drizzle",
                  "55": "Dense drizzle",
                  "56": "Light freezing drizzle",
                  "57": "Dense freezing drizzle",
                  "61": "Slight rain",
                  "63": "Moderate rain",
                  "65": "Heavy rain",
                  "66": "Light freezing rain",
                  "67": "Heavy freezing rain",
                  "71": "Slight snow fall",
                  "73": "Moderate snow fall",
                  "75": "Heavy snow fall",
                  "77": "Snow grains",
                  "80": "Slight rain showers",
                  "81": "Moderate rain showers",
                  "82": "Violent rain showers",
                  "85": "Slight snow showers",
                  "86": "Heavy snow showers",
                  "95": "Thunderstorm",
                  "96": "Thunderstorm with slight hail",
                  "99": "Thunderstorm with heavy hail"
                }}
        publish:
          - temperature: '${cs_json_query(return_result,"$.current_weather.temperature")}'
          - windspeed: '${cs_json_query(return_result,"$.current_weather.windspeed")}'
          - winddirection: '${cs_json_query(return_result,"$.current_weather.winddirection")}'
          - weathercode: "${cs_replace(cs_replace(cs_json_query(return_result,\"$.current_weather.weathercode\"),'[','\"'),']','\"')}"
          - wc: '${cs_json_query(wc_lookup,"$."+weathercode)}'
        navigate:
          - SUCCESS: get_compass_label
          - FAILURE: on_failure
    - get_compass_label:
        do:
          smax_ssx.samples.get_current_weather.get_compass_label:
            - wind_direction: "${winddirection.strip('[').strip(']').strip('\"')}"
        publish:
          - label
        navigate:
          - SUCCESS: get_wind_speed
    - get_wind_speed:
        do:
          smax_ssx.samples.get_current_weather.get_wind_speed:
            - wind_speed: "${windspeed.strip('[').strip(']').strip('\"')}"
        publish:
          - force
          - description
        navigate:
          - SUCCESS: SUCCESS
  outputs:
    - temperature: "${temperature.strip('[').strip(']').strip('\"')}"
    - windspeed: '${description+" ("+force+" Bft)"}'
    - winddirection: '${label}'
    - weathercode: "${wc.strip('[').strip(']').strip('\"')}"
    - longitude: '${longitude}'
    - latitude: '${latitude}'
    - cty: "${cty.strip('[').strip(']').strip('\"')}"
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      get_lat_and_long_for_selected_city:
        x: 40
        'y': 80
      query_openmeteo_for_current_weather:
        x: 240
        'y': 40
      get_compass_label:
        x: 240
        'y': 200
      get_wind_speed:
        x: 440
        'y': 200
        navigate:
          7284a81f-b87b-746f-b085-0fbecc97aed6:
            targetId: 81234978-f454-dea9-8696-e98b76db92ac
            port: SUCCESS
    results:
      SUCCESS:
        81234978-f454-dea9-8696-e98b76db92ac:
          x: 520
          'y': 40
