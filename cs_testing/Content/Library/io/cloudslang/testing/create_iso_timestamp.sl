namespace: io.cloudslang.testing
flow:
  name: create_iso_timestamp
  workflow:
    - do_nothing:
        do:
          io.cloudslang.base.utils.do_nothing: []
        publish:
          - begin_date: "${__import__('datetime').datetime.now().strftime('%Y-%m-%dT00%%3A00%%3A00')}"
          - end_date: "${(__import__('datetime').datetime.now() + __import__('datetime').timedelta(days=1)).strftime('%Y-%m-%dT00%%3A00%%3A00')}"
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      do_nothing:
        x: 200
        'y': 200
        navigate:
          a6e006ab-5a2e-1955-a85c-c9ae2ae82366:
            targetId: 6ef7b348-b445-9d7a-bd4d-0ca2cd594a0b
            port: SUCCESS
    results:
      SUCCESS:
        6ef7b348-b445-9d7a-bd4d-0ca2cd594a0b:
          x: 400
          'y': 200
