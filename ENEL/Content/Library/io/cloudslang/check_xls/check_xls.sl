namespace: io.cloudslang.check_xls
flow:
  name: check_xls
  inputs:
    - xls:
        prompt:
          type: multi-choice
          message: Select the xls file
          options: 'valid.xlsx,invalid.xlsx'
    - username: evkruining
    - password:
        default: blaat1
        sensitive: true
  workflow:
    - get_xls:
        do:
          io.cloudslang.base.ssh.ssh_command:
            - host: localhost
            - command: "${'smbclient //192.168.2.4/Transfer -U '+username+'%'+password+' -c \"get /'+xls+' /tmp/names-1.xls\"'}"
            - username: root
            - password:
                value: "${get_sp('onboarding.root_password')}"
                sensitive: true
        navigate:
          - SUCCESS: get_cell
          - FAILURE: on_failure
    - get_cell:
        do:
          io.cloudslang.base.excel.get_cell:
            - excel_file_name: /tmp/names-1.xls
            - worksheet_name: Blad1
            - row_index: '2'
            - column_index: '1'
        publish:
          - line: '${return_result}'
        navigate:
          - SUCCESS: compare_numbers
          - FAILURE: on_failure
    - remove_xls:
        do:
          io.cloudslang.base.ssh.ssh_command:
            - host: localhost
            - command: rm /tmp/names-1.xls
            - username: root
            - password:
                value: "${get_sp('root_password')}"
                sensitive: true
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
    - compare_numbers:
        do:
          io.cloudslang.base.math.compare_numbers:
            - value1: '${line}'
            - value2: '0'
        navigate:
          - GREATER_THAN: remove_xls
          - EQUALS: remove_xls_1
          - LESS_THAN: remove_xls_1
    - remove_xls_1:
        do:
          io.cloudslang.base.ssh.ssh_command:
            - host: localhost
            - command: rm /tmp/names-1.xls
            - username: root
            - password:
                value: "${get_sp('root_password')}"
                sensitive: true
        navigate:
          - SUCCESS: FAILURE
          - FAILURE: on_failure
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      get_xls:
        x: 80
        'y': 80
      get_cell:
        x: 280
        'y': 80
      remove_xls:
        x: 720
        'y': 80
        navigate:
          15e94299-4184-5f96-f9b5-b888561f9de3:
            targetId: c13b05fe-2c38-a057-1660-6ea39e67c4e9
            port: SUCCESS
      compare_numbers:
        x: 480
        'y': 80
      remove_xls_1:
        x: 480
        'y': 320
        navigate:
          a13fbf44-3ce4-4e8e-91a7-c702f7704483:
            targetId: a48bc992-1ce2-a1a5-2d73-a71cb255c1ba
            port: SUCCESS
    results:
      FAILURE:
        a48bc992-1ce2-a1a5-2d73-a71cb255c1ba:
          x: 880
          'y': 320
      SUCCESS:
        c13b05fe-2c38-a057-1660-6ea39e67c4e9:
          x: 880
          'y': 80
