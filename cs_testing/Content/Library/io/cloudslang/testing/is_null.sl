namespace: io.cloudslang.testing
flow:
  name: is_null
  inputs:
    - flow_input_0:
        default: ' '
        required: false
  workflow:
    - length:
        do:
          io.cloudslang.base.strings.length:
            - origin_string: '${flow_input_0}'
        publish:
          - length
        navigate:
          - SUCCESS: SUCCESS
  results:
    - SUCCESS
extensions:
  graph:
    steps:
      length:
        x: 120
        'y': 160
        navigate:
          083c43fd-98cc-7673-df68-459829ebdcb7:
            targetId: 2815a174-afde-d78d-d16f-c54bd1ae667d
            port: SUCCESS
    results:
      SUCCESS:
        2815a174-afde-d78d-d16f-c54bd1ae667d:
          x: 400
          'y': 200
