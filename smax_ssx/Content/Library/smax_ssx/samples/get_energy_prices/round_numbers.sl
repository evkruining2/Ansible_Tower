namespace: smax_ssx.samples.get_energy_prices
flow:
  name: round_numbers
  inputs:
    - list
    - lead: '*'
  workflow:
    - list_iterator:
        do:
          io.cloudslang.base.lists.list_iterator:
            - list: '${list}'
        publish:
          - result_string
        navigate:
          - HAS_MORE: round_to_3_decimals_1
          - NO_MORE: do_nothing
          - FAILURE: on_failure
    - add_element:
        do:
          io.cloudslang.base.lists.add_element:
            - list: '${lead}'
            - element: '${output}'
            - delimiter: ','
        publish:
          - lead: '${return_result}'
        navigate:
          - SUCCESS: list_iterator
          - FAILURE: on_failure
    - do_nothing:
        do:
          io.cloudslang.base.utils.do_nothing:
            - lead: '${lead}'
        publish:
          - tariff_list: '${cs_substring(lead,2)}'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
    - round_to_3_decimals_1:
        do:
          smax_ssx.samples.get_energy_prices.round_to_3_decimals:
            - input: '${result_string}'
        publish:
          - output
        navigate:
          - SUCCESS: add_element
  outputs:
    - tariff_list
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      list_iterator:
        x: 80
        'y': 80
      add_element:
        x: 80
        'y': 360
      do_nothing:
        x: 280
        'y': 80
        navigate:
          00fe20ff-56b3-ec19-7f10-17402c989450:
            targetId: a7601524-c572-ffe6-45a2-83e9e6534e53
            port: SUCCESS
      round_to_3_decimals_1:
        x: 280
        'y': 360
    results:
      SUCCESS:
        a7601524-c572-ffe6-45a2-83e9e6534e53:
          x: 440
          'y': 240
