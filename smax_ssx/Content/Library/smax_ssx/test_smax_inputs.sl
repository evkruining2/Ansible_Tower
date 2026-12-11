########################################################################################################################
#!!
#! @description: Flow to test the SMAX service offering integration with OO to see what values SMAX can pass along to OO for further processing
#!!#
########################################################################################################################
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
    - worker: EVK_RAS
  workflow:
    - do_nothing:
        worker_group: '${worker}'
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
          - SUCCESS: do_nothing_1
          - FAILURE: on_failure
    - do_nothing_1:
        worker_group: RAS_Operator_Path
        do:
          io.cloudslang.base.utils.do_nothing: []
        navigate:
          - SUCCESS: do_nothing_2
          - FAILURE: on_failure
    - do_nothing_2:
        worker_group: '${worker}'
        do:
          io.cloudslang.base.utils.do_nothing: []
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  outputs:
    - reqid: '${request_id}'
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      do_nothing:
        x: 120
        'y': 160
      do_nothing_1:
        x: 320
        'y': 200
      do_nothing_2:
        x: 480
        'y': 400
        navigate:
          03319c50-15d8-574f-3a32-5aa3ee6af67d:
            targetId: 6584b202-b6b5-089b-406c-d73b2e4ea542
            port: SUCCESS
    results:
      SUCCESS:
        6584b202-b6b5-089b-406c-d73b2e4ea542:
          x: 560
          'y': 200
