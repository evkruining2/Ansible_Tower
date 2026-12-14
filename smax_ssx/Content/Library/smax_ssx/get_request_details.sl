namespace: smax_ssx
flow:
  name: get_request_details
  inputs:
    - saw_url:
        default: "${get_sp('smax_ssx.smax_url')}"
    - tenant_id: "${get_sp('smax_ssx.tenant_id')}"
    - username:
        default: "${get_sp('smax_ssx.username')}"
    - password:
        default: "${get_sp('smax_ssx.password')}"
        required: true
        sensitive: true
    - entity_id
    - fields:
        default: UserOptions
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
          - complexTypeDescriptor: '${str(cs_json_query(result_json,"$.DynamicComplexTypeRefName_c"))[2:-2]}'
          - all_values_json: '${result_json}'
        navigate:
          - SUCCESS: check_if_userOptions_is_empty
    - get_display_names:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: "${saw_url+'/rest/' +tenant_id+ '/rms/userOptions?filter=complexTypeDescriptor.name=\\'' +complexTypeDescriptor+ '\\''}"
            - headers: "${'Authorization: Bearer ' +sso_token}"
            - all_values_json: '${all_values_json}'
        publish:
          - result_json: '${return_result}'
          - definitions_json: "${{item['name']: item['localized_label'] for item in __import__('json').loads(return_result)['results'][0]['complexTypeDescriptor']['property_descriptors']}}"
          - mapping: "${__import__('json').dumps({label: (value[:-2] if isinstance(value, str) and value.endswith('_c') else value) for key, label in __import__('json').loads(definitions_json).items() if key in __import__('json').loads(all_values_json) for value in [__import__('json').loads(all_values_json)[key]]})}"
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
    - check_if_userOptions_is_empty:
        do:
          io.cloudslang.base.strings.length:
            - origin_string: '${all_values_json}'
        publish:
          - length
        navigate:
          - SUCCESS: compare_numbers
    - compare_numbers:
        do:
          io.cloudslang.base.math.compare_numbers:
            - value1: '${length}'
            - value2: '2'
        navigate:
          - GREATER_THAN: get_display_names
          - EQUALS: SUCCESS
          - LESS_THAN: SUCCESS
  outputs:
    - sso_token: '${sso_token}'
    - mapping: '${mapping}'
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    navigate:
      ee49e444-a77e-b935-4062-a25ebe368153:
        targetId: 2ff61424-2ba6-e946-0c62-07c7767e3ec9
        port: SUCCESS
    steps:
      get_sso_token:
        x: 40
        'y': 80
      get_request:
        x: 200
        'y': 80
      get_values_from_smax:
        x: 400
        'y': 80
      get_display_names:
        x: 600
        'y': 280
        navigate:
          304bfaec-6780-23cb-4e95-a7dbb71a8812:
            targetId: 2ff61424-2ba6-e946-0c62-07c7767e3ec9
            port: SUCCESS
      check_if_userOptions_is_empty:
        x: 600
        'y': 80
      compare_numbers:
        x: 800
        'y': 80
        navigate:
          dc1f5f51-c0ba-bf76-9b32-a6d8eaf0db6b:
            targetId: 2ff61424-2ba6-e946-0c62-07c7767e3ec9
            port: LESS_THAN
          621ca04c-ca67-6715-f2e0-b1c78244ed8c:
            targetId: 2ff61424-2ba6-e946-0c62-07c7767e3ec9
            port: EQUALS
    results:
      SUCCESS:
        2ff61424-2ba6-e946-0c62-07c7767e3ec9:
          x: 800
          'y': 320
