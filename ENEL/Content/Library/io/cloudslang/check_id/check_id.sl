namespace: io.cloudslang.check_id
flow:
  name: check_id
  inputs:
    - id:
        prompt:
          type: multi-choice
          message: Select the ID to process
          options: 'valid.jpg,invalid.jpg'
    - username: evkruining
    - password:
        default: blaat1
        sensitive: true
  workflow:
    - get_jpg:
        do:
          io.cloudslang.base.ssh.ssh_command:
            - host: localhost
            - command: "${'smbclient //192.168.2.4/Transfer -U '+username+'%'+password+' -c \"get /'+id+' /tmp/id.jpg\"'}"
            - username: root
            - password:
                value: "${get_sp('onboarding.root_password')}"
                sensitive: true
        navigate:
          - SUCCESS: tesseract_setup
          - FAILURE: on_failure
    - tesseract_setup:
        do:
          io.cloudslang.tesseract.ocr.utils.tesseract_setup:
            - data_path: /tmp/tesseract
        publish:
          - data_path_output
        navigate:
          - SUCCESS: extract_text_from_image
          - FAILURE: on_failure
    - extract_text_from_image:
        do:
          io.cloudslang.tesseract.ocr.extract_text_from_image:
            - file_path: /tmp/id.jpg
            - data_path: '${data_path_output}'
            - language: ENG
            - text_blocks: 'true'
            - deskew: 'true'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      extract_text_from_image:
        x: 280
        'y': 280
        navigate:
          c26546cb-cde4-8dd2-46b4-6b3c9d84a2df:
            targetId: 3ce2a01c-ae2f-beee-ee1e-ce80aec07308
            port: SUCCESS
      tesseract_setup:
        x: 80
        'y': 280
      get_jpg:
        x: 80
        'y': 80
    results:
      SUCCESS:
        3ce2a01c-ae2f-beee-ee1e-ce80aec07308:
          x: 480
          'y': 280
