namespace: smax_ssx
flow:
  name: launch_flow_with_smax_inputs
  inputs:
    - oo_url: 'https://oo.eu3-smax.saas.microfocus.com/oo/rest/v1/344974513/executions'
    - tenant_id: '344974513'
    - entity_id: '382970'
  workflow:
    - get_request_details:
        do:
          smax_ssx.get_request_details:
            - tenant_id: '${tenant_id}'
            - entity_id: '${entity_id}'
            - uuid: '${uuid}'
            - run_name: '${uuid}'
        publish:
          - mapped_json: '${mapping}'
          - uuid: '${str(cs_json_query(mapping,"$.uuid"))[2:-2]}'
          - sso_token
          - flow_input_json: |-
              ${__import__('json').dumps({
                  'flowUuid': uuid,
                  'logLevel': 'STANDARD',
                  'inputPromptUseBlank': False,
                  'inputs': {
                      key.lower().replace(' ', '_'): value
                      for key, value in __import__('json').loads(mapped_json).items()
                  },
                  'triggerType': 'MANUAL'
              })}
        navigate:
          - FAILURE: on_failure
          - SUCCESS: launch_oo_flow
    - launch_oo_flow:
        do:
          io.cloudslang.base.http.http_client_post:
            - url: '${oo_url}'
            - headers: "${'X-auth-token:'+sso_token}"
            - body: '${flow_input_json}'
            - content_type: application/json
        publish:
          - runid: '${return_result}'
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
        x: 360
        'y': 160
        navigate:
          a73d0771-9c51-97a2-6f8d-44e0d5e57534:
            targetId: d7f0d959-6673-7c6d-c1d4-ecf35841b3eb
            port: SUCCESS
    results:
      SUCCESS:
        d7f0d959-6673-7c6d-c1d4-ecf35841b3eb:
          x: 640
          'y': 160
