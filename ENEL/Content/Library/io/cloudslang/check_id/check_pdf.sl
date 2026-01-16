namespace: io.cloudslang.check_id
flow:
  name: check_pdf
  workflow:
    - tesseract_setup:
        do:
          io.cloudslang.tesseract.ocr.utils.tesseract_setup:
            - data_path: /tmp/tesseract
        publish:
          - data_path_output
        navigate:
          - SUCCESS: extract_text_from_pdf
          - FAILURE: on_failure
    - extract_text_from_pdf:
        do:
          io.cloudslang.tesseract.ocr.extract_text_from_pdf:
            - file_path: /tmp/test.pdf
            - data_path: '${data_path_output}'
            - language: ENG
            - text_blocks: 'true'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  results:
    - FAILURE
    - SUCCESS
extensions:
  graph:
    steps:
      tesseract_setup:
        x: 160
        'y': 160
      extract_text_from_pdf:
        x: 320
        'y': 360
        navigate:
          fe894c73-c901-3275-8144-a39e587b6cd2:
            targetId: aacd0b00-721b-3cf7-6414-e14cd5b7ff5a
            port: SUCCESS
    results:
      SUCCESS:
        aacd0b00-721b-3cf7-6414-e14cd5b7ff5a:
          x: 480
          'y': 200
