########################################################################################################################
#!!
#! @input saw_url: The Service Management Automation X URL to make the request to.
#!                 Examples: scheme://{serverAddress}.
#! @input tenant_id: The OpenText SMAX tenant Id.
#! @input username: The user name used for authentication.
#! @input password: The password used for authentication.
#!!#
########################################################################################################################
namespace: smax_ssx
flow:
  name: get_userOptions_from_offering
  inputs:
    - saw_url: 'https://eu3-smax.saas.microfocus.com'
    - tenant_id: '344974513'
    - username: ekruining@opentext.com
    - password:
        default: 'Opsware123!'
        sensitive: true
    - offering_id: '383006'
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
          - SUCCESS: get_offering
    - get_offering:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: "${saw_url + '/rest/' + tenant_id + '/ems/Offering?filter=Id%20eq%20' + offering_id + '&layout=Id,DisplayLabel,UserOptions'}"
            - headers: "${'Authorization: Bearer ' +sso_token}"
        publish:
          - user_option_type: "${__import__('json').loads(__import__('json').loads(return_result)['entities'][0]['properties']['UserOptions'])['complexTypeProperties'][0]['properties']['DynamicComplexTypeRefName_c']}"
        navigate:
          - SUCCESS: get_userOptions
          - FAILURE: on_failure
    - get_userOptions:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: "${saw_url + '/rest/' + tenant_id + '/rms/userOptions?filter=complexTypeDescriptor.name%3D%27' + user_option_type + '%27'}"
            - headers: "${'Authorization: Bearer ' + sso_token + '\\nAccept: application/json'}"
            - content_type: application/json
        publish:
          - localized_labels: "${', '.join([item['localized_label'] for item in __import__('json').loads(return_result)['results'][0]['complexTypeDescriptor']['property_descriptors']])}"
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  outputs:
    - localized_labels: '${localized_labels}'
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      get_sso_token:
        x: 196
        'y': 195
      get_offering:
        x: 400
        'y': 200
      get_userOptions:
        x: 600
        'y': 200
        navigate:
          6dc6c2c1-c9a3-215b-4456-63073df3fa8c:
            targetId: bc653638-4ce9-d504-2bd1-02ee0635e6d8
            port: SUCCESS
    results:
      SUCCESS:
        bc653638-4ce9-d504-2bd1-02ee0635e6d8:
          x: 760
          'y': 480
