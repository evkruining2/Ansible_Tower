namespace: smax_ssx
flow:
  name: get_flow_inputs
  inputs:
    - smax_authorisation_url: 'https://eu3-smax.saas.microfocus.com/idm-service/v3.0/tokens'
    - tenantid: '344974513'
    - username: ekruining@opentext.com
    - password:
        default: 'Opsware123!'
        sensitive: true
    - uuid
    - oo_api_url: 'https://oo.eu3-smax.saas.microfocus.com/oo'
  workflow:
    - request_token:
        do:
          io.cloudslang.base.http.http_client_post:
            - url: '${smax_authorisation_url}'
            - body: "${'{'+\\\n'  \"passwordCredentials\": {'+\\\n'    \"username\": \"' +username+ '\",'+\\\n'    \"password\": \"' +password+ '\"'+\\\n'  },'+\\\n'  \"tenantName\": \"' +tenantid+ '\"'+\\\n'}'}"
            - content_type: application/json
        publish:
          - sso_token: '${cs_json_query(return_result,"$.token.id")}'
          - token: "${sso_token.removeprefix('[\"').removesuffix('\"]')}"
        navigate:
          - SUCCESS: get_oo_flow_inputs
          - FAILURE: on_failure
    - get_oo_flow_inputs:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: '${oo_api_url+"/rest/v1/" +tenantid+ "/flows/" +uuid+ "/inputs"}'
            - headers: "${'X-auth-token:'+token}"
            - content_type: application/json
        publish:
          - raw_inputs: '${cs_json_query(return_result,"$..name")}'
          - flow_inputs: "${cs_replace(raw_inputs.removeprefix('[\"').removesuffix('\"]'),'\"','')}"
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  outputs:
    - flow_inputs: '${flow_inputs}'
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      request_token:
        x: 156
        'y': 136
      get_oo_flow_inputs:
        x: 400
        'y': 160
        navigate:
          4e4067e3-836c-cd26-324d-8f2627bfcef8:
            targetId: baf1d5cd-8d6b-c317-2343-1c29b7d088b7
            port: SUCCESS
    results:
      SUCCESS:
        baf1d5cd-8d6b-c317-2343-1c29b7d088b7:
          x: 640
          'y': 160
