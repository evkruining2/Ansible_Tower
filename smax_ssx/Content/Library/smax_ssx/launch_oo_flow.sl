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
        default: test
    - oo_url:
        default: 'https://oo.eu3-smax.saas.microfocus.com/oo/rest/v1/344974513/executions'
    - tenantid:
        default: '344974513'
    - smax_authorisation_url:
        default: 'https://eu3-smax.saas.microfocus.com/idm-service/v3.0/tokens'
  workflow:
    - http_client_post_1:
        do:
          io.cloudslang.base.http.v2_0.http_client_post:
            - url: '${smax_authorisation_url}'
            - auth_type: basic
            - trust_all_roots: 'true'
            - headers: 'Content-Type: application/json'
            - content_type: application/json
            - body: "${'{' + '\"passwordCredentials\":{' + '\"username\":\"' + username + '\",' + '\"password\":\"' + password + '\"' + '},' + '\"tenantName\":\"' + tenantid + '\"' + '}'}"
            - hostname_verifier: 'false'
        publish:
          - sso_token: '${__import__("json").loads(return_result)["token"]}'
        navigate:
          - FAILURE: on_failure
          - SUCCESS: http_client_post
    - http_client_post:
        do:
          io.cloudslang.base.http.v2_0.http_client_post:
            - url: '${oo_url}'
            - username: '${username}'
            - password:
                value: '${password}'
                sensitive: true
            - headers: "${'X-auth-token: ' + sso_token}"
            - content_type: application/json
            - body: |
                {
                  "flowUuid": "random_users.get_current_weather",
                  "runName": "Get_current_weather",
                  "logLevel": "STANDARD",
                  "inputPromptUseBlank": false,
                  "inputs": {
                    "city": "asadasas"
                  },
                  "triggerType": "MANUAL"
                }
        navigate:
          - FAILURE: on_failure
          - SUCCESS: SUCCESS
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      http_client_post_1:
        x: 100
        'y': 150
      http_client_post:
        x: 400
        'y': 150
        navigate:
          bd2c4b8b-1955-667b-1a46-617849f31836:
            targetId: 2d3a7b33-5a23-834b-9629-944a03e29763
            port: SUCCESS
    results:
      SUCCESS:
        2d3a7b33-5a23-834b-9629-944a03e29763:
          x: 700
          'y': 150
