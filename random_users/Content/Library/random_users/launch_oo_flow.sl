########################################################################################################################
#!!
#! @input smax_authorisation_url: URL to which the call is made.
#!!#
########################################################################################################################
namespace: random_users
flow:
  name: launch_oo_flow
  inputs:
    - username: ekruining@opentext.com
    - password:
        default: ********
        sensitive: true
    - uuid: test
    - oo_url: test
    - tenantid: '344974513'
    - smax_authorisation_url: 'https://eu3-smax.saas.microfocus.com/idm-service/v3.0/tokens'
  workflow:
    - http_client_post_1:
        do:
          io.cloudslang.base.http.v2_0.http_client_post:
            - url: '${smax_authorisation_url}'
            - auth_type: basic
            - trust_all_roots: 'true'
            - headers: 'Content-Type: application/json'
            - content_type: application/json
            - body: "${'{' +\\\n'\"passwordCredentials\":{' +\\\n'\"username\":\"' + username + '\",' +\\\n'\"password\":\"' + password + '\"' +\\\n'},' +\\\n'\"tenantName\":\"' + tenantid + '\"' +\\\n'}'}"
            - hostname_verifier: 'false'
        publish:
          - return_result
        navigate:
          - FAILURE: on_failure
          - SUCCESS: http_client_post
    - http_client_post:
        do:
          io.cloudslang.base.http.v2_0.http_client_post:
            - url: 'https://oo.eu3-smax.saas.microfocus.com/oo/rest/v1/344974513/executions'
            - username: '${username}'
            - password:
                value: '${password}'
                sensitive: true
            - headers: "${'\"X-auth-token: \"'+sso_token+'\"'}"
            - body: |-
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
        x: 120
        'y': 160
      http_client_post:
        x: 280
        'y': 240
        navigate:
          aebed042-a5fa-3032-eea4-040c3f829444:
            targetId: bcd71462-9dc6-715d-77de-25b6e291cebd
            port: SUCCESS
    results:
      SUCCESS:
        bcd71462-9dc6-715d-77de-25b6e291cebd:
          x: 480
          'y': 200

