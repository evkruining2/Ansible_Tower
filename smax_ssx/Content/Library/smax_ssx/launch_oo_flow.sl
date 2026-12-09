namespace: smax_ssx
flow:
  name: launch_oo_flow
  inputs:
    - username:
        default: ekruining@opentext.com
    - password:
        default: 'Opsware123!'
        required: true
        sensitive: true
    - uuid:
        default: random_users.get_current_weather
    - inputname1: city
    - inputvalue1
    - oo_url:
        default: 'https://oo.eu3-smax.saas.microfocus.com/oo/rest/v1/344974513/executions'
    - tenantid:
        default: '344974513'
    - smax_authorisation_url:
        default: 'https://eu3-smax.saas.microfocus.com/idm-service/v3.0/tokens'
  workflow:
    - http_client_post_2:
        do:
          io.cloudslang.base.http.http_client_post:
            - url: '${smax_authorisation_url}'
            - body: "${'{'+\\\n'  \"passwordCredentials\": {'+\\\n'    \"username\": \"' +username+ '\",'+\\\n'    \"password\": \"' +password+ '\"'+\\\n'  },'+\\\n'  \"tenantName\": \"' +tenantid+ '\"'+\\\n'}'}"
            - content_type: application/json
        publish:
          - sso_token: '${cs_json_query(return_result,"$.token.id")}'
          - token: "${sso_token.removeprefix('[\"').removesuffix('\"]')}"
        navigate:
          - SUCCESS: http_client_post_1
          - FAILURE: on_failure
    - http_client_post_1:
        do:
          io.cloudslang.base.http.http_client_post:
            - url: '${oo_url}'
            - headers: "${'X-auth-token:'+token}"
            - body: "${'{'+\\\n'  \"flowUuid\": \"' +uuid+ '\",'+\\\n'  \"runName\": \"Get_current_weather\",'+\\\n'  \"logLevel\": \"STANDARD\",'+\\\n'  \"inputPromptUseBlank\": false,'+\\\n'  \"inputs\": {'+\\\n'    \"' +inputname1+ '\": \"' +inputvalue1+ '\"'+\\\n'  },'+\\\n'  \"triggerType\": \"MANUAL\"'+\\\n'}'}"
            - content_type: application/json
        publish:
          - runid: '${return_result}'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  outputs:
    - run_id: '${run_id}'
    - runid: '${runid}'
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      http_client_post_2:
        x: 120
        'y': 160
      http_client_post_1:
        x: 400
        'y': 160
        navigate:
          93650162-935d-bbed-14fb-7186e9edba2c:
            targetId: 2d3a7b33-5a23-834b-9629-944a03e29763
            port: SUCCESS
    results:
      SUCCESS:
        2d3a7b33-5a23-834b-9629-944a03e29763:
          x: 700
          'y': 150
