namespace: smax_ssx
flow:
  name: launch_flow_with_smax_inputs
  inputs:
    - json_path: $.Cityselector_c
    - uuid: random_users.get_current_weather
    - inputname: city
  workflow:
    - get_request_details:
        do:
          smax_ssx.get_request_details:
            - query: '${json_path}'
        publish:
          - result_json: '${cs_json_query(result_json,query)}'
          - output_0: '${query}'
          - inputvalue: "${result_json.removeprefix('[\"').removesuffix('\"]')}"
        navigate:
          - FAILURE: on_failure
          - SUCCESS: launch_oo_flow
    - launch_oo_flow:
        do:
          smax_ssx.launch_oo_flow:
            - uuid: '${uuid}'
            - inputname1: '${inputname}'
            - inputvalue1: '${inputvalue}'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      get_request_details:
        x: 120
        'y': 160
      launch_oo_flow:
        x: 320
        'y': 160
        navigate:
          276e8f16-ebf4-215f-b83c-ad640c894b13:
            targetId: d7f0d959-6673-7c6d-c1d4-ecf35841b3eb
            port: SUCCESS
    results:
      SUCCESS:
        d7f0d959-6673-7c6d-c1d4-ecf35841b3eb:
          x: 560
          'y': 160
