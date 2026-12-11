namespace: smax_ssx
flow:
  name: test_smax_inputs
  inputs:
    - request_id:
        required: false
    - offering_id:
        required: false
    - user_id:
        required: false
    - email_id:
        required: false
    - flow_input_0:
        required: false
    - flow_input_1:
        required: false
    - flow_input_2:
        required: false
  workflow:
    - do_nothing:
        do:
          io.cloudslang.base.utils.do_nothing:
            - request_id: '${request_id}'
            - offering_id: '${offering_id}'
            - email_id: '${email_id}'
            - user_id: '${user_id}'
            - flow_input_0: '${flow_input_0}'
            - flow_input_1: '${flow_input_1}'
            - flow_input_2: '${flow_input_2}'
        publish:
          - request_id
          - offering_id
          - email_id
          - user_id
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
        x: 120
        'y': 160
        navigate:
          2ac19bb2-5fdf-8dfe-19e4-e0b2305a3984:
            targetId: 6584b202-b6b5-089b-406c-d73b2e4ea542
            port: SUCCESS
    results:
      SUCCESS:
        6584b202-b6b5-089b-406c-d73b2e4ea542:
          x: 360
          'y': 200
