namespace: io.cloudslang.base.datetime
flow:
  name: calculate_yesterday_epoch
  workflow:
    - get_yesterday_epoch:
        do:
          io.cloudslang.base.datetime.get_yesterday_epoch: []
        publish:
          - yesterday_epoch
          - yesterday_str
        navigate:
          - SUCCESS: SUCCESS
  outputs:
    - yesterday_epoch: '${yesterday_epoch}'
  results:
    - SUCCESS
extensions:
  graph:
    steps:
      get_yesterday_epoch:
        x: 360
        'y': 200
        navigate:
          78e21b5e-601b-648d-525c-bf78b267ee23:
            targetId: f818da42-e48d-b766-08b8-3f5e5db07eac
            port: SUCCESS
    results:
      SUCCESS:
        f818da42-e48d-b766-08b8-3f5e5db07eac:
          x: 560
          'y': 200
