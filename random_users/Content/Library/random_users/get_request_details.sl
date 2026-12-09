########################################################################################################################
#!!
#! @input saw_url: The Service Management Automation X URL to make the request to.
#!                 Examples: scheme://{serverAddress}.
#! @input tenant_id: The OpenText SMAX tenant Id.
#! @input username: The user name used for authentication.
#! @input password: The password used for authentication.
#! @input entity_id: The OpenText SMAX entity Id.
#! @input fields: The entity fields to get, separated by ",".
#!                Examples: Id,Status,OwnedByPerson,OwnedByPerson.Name,OwnedByPerson.Email
#!!#
########################################################################################################################
namespace: random_users
flow:
  name: get_request_details
  inputs:
    - saw_url: 'https://eu3-smax.saas.microfocus.com'
    - tenant_id: '344974513'
    - username: ekruining@opentext.com
    - password:
        default: ********
        sensitive: true
    - entity_id: '382457'
    - fields: UserOptions
  workflow:
    - get_sso_token:
        do:
          io.cloudslang.opentext.service_management_automation_x.commons.get_sso_token:
            - saw_url: '${saw_url}'
            - tenant_id: '${tenant_id}'
            - username: '${username}'
            - password:
                value: '${password}'
                sensitive: true
        publish:
          - sso_token
        navigate:
          - FAILURE: on_failure
          - SUCCESS: get_request
    - get_request:
        do:
          io.cloudslang.opentext.service_management_automation_x.requests.get_request:
            - saw_url: '${saw_url}'
            - sso_token: '${sso_token}'
            - tenant_id: '${tenant_id}'
            - entity_id: '${entity_id}'
            - fields: '${fields}'
        publish:
          - entity_json: '${return_result}'
        navigate:
          - FAILURE: on_failure
          - SUCCESS: get_values_from_smax
          - NO_RESULTS: get_values_from_smax
    - get_values_from_smax:
        do:
          smax_ssx.get_values_from_smax:
            - raw_json: '${entity_json}'
        publish:
          - result_json
          - all_values
        navigate:
          - SUCCESS: SUCCESS
  outputs:
    - result_json: '${result_json}'
    - all_values: '${all_values}'
    - sso_token: '${sso_token}'
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      get_sso_token:
        x: 120
        'y': 120
      get_request:
        x: 280
        'y': 120
      get_values_from_smax:
        x: 440
        'y': 120
        navigate:
          ee49e444-a77e-b935-4062-a25ebe368153:
            targetId: 2ff61424-2ba6-e946-0c62-07c7767e3ec9
            port: SUCCESS
    results:
      SUCCESS:
        2ff61424-2ba6-e946-0c62-07c7767e3ec9:
          x: 600
          'y': 120

