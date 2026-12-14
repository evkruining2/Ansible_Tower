########################################################################################################################
#!!
#! @input tenant_id: The OpenText SMAX tenant Id.
#! @input username: The user name used for authentication.
#! @input password: The password used for authentication.
#!!#
########################################################################################################################
namespace: smax_ssx
flow:
  name: get_userOptions_from_offering
  inputs:
    - saw_url: "${get_sp('smax_ssx.smax_url')}"
    - tenant_id: "${get_sp('smax_ssx.tenant_id')}"
    - username: "${get_sp('smax_ssx.username')}"
    - password:
        default: "${get_sp('smax_ssx.password')}"
        sensitive: true
    - offering_id: '383006'
  workflow:
    - request_token:
        do:
          io.cloudslang.base.http.http_client_post:
            - url: "${saw_url+'/idm-service/v3.0/tokens'}"
            - body: "${'{'+\\\n'  \"passwordCredentials\": {'+\\\n'    \"username\": \"' +username+ '\",'+\\\n'    \"password\": \"' +password+ '\"'+\\\n'  },'+\\\n'  \"tenantName\": \"' +tenant_id+ '\"'+\\\n'}'}"
            - content_type: application/json
        publish:
          - sso_token: '${cs_json_query(return_result,"$.token.id")}'
          - token: "${sso_token.removeprefix('[\"').removesuffix('\"]')}"
        navigate:
          - SUCCESS: get_offering
          - FAILURE: on_failure
    - get_offering:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: "${saw_url + '/rest/' + tenant_id + '/ems/Offering?filter=Id%20eq%20' + offering_id + '&layout=Id,DisplayLabel,UserOptions'}"
            - headers: "${'Authorization: Bearer ' +token}"
        publish:
          - user_option_type: "${__import__('json').loads(__import__('json').loads(return_result)['entities'][0]['properties']['UserOptions'])['complexTypeProperties'][0]['properties']['DynamicComplexTypeRefName_c']}"
        navigate:
          - SUCCESS: get_userOptions
          - FAILURE: on_failure
    - get_userOptions:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: "${saw_url + '/rest/' + tenant_id + '/rms/userOptions?filter=complexTypeDescriptor.name%3D%27' + user_option_type + '%27'}"
            - headers: "${'Authorization: Bearer ' + token + '\\nAccept: application/json'}"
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
      request_token:
        x: 40
        'y': 120
      get_offering:
        x: 200
        'y': 120
      get_userOptions:
        x: 360
        'y': 120
        navigate:
          6dc6c2c1-c9a3-215b-4456-63073df3fa8c:
            targetId: bc653638-4ce9-d504-2bd1-02ee0635e6d8
            port: SUCCESS
    results:
      SUCCESS:
        bc653638-4ce9-d504-2bd1-02ee0635e6d8:
          x: 560
          'y': 120
