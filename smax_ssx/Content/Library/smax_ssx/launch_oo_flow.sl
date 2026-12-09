namespace: smax_ssx

flow:
  name: launch_oo_flow

  inputs:
    - username:
        default: 'ekruining@opentext.com'
    - password:
        required: true
        sensitive: true
    - uuid:
        default: 'test'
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
