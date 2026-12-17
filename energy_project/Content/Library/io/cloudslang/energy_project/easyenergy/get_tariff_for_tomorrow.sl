########################################################################################################################
#!!
#! @input easy_energy_url: URL to which the call is made.
#!!#
########################################################################################################################
namespace: io.cloudslang.energy_project.easyenergy
flow:
  name: get_tariff_for_tomorrow
  inputs:
    - easy_energy_url: 'https://price-graph.acc-mijn.easyenergy.com'
  workflow:
    - create_iso_timestamp:
        do:
          io.cloudslang.base.utils.do_nothing: []
        publish:
          - begin_date: "${(__import__('datetime').datetime.now() + __import__('datetime').timedelta(days=1)).strftime('%Y-%m-%dT00%%3A00%%3A00')}"
          - end_date: "${(__import__('datetime').datetime.now() + __import__('datetime').timedelta(days=2)).strftime('%Y-%m-%dT00%%3A00%%3A00')}"
        navigate:
          - SUCCESS: http_client_get
          - FAILURE: on_failure
    - http_client_get:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: "${easy_energy_url+'/api/prices?start=' + begin_date + '&end=' + end_date + '&type=electricity&granularity=hour'}"
        publish:
          - json_array: '${return_result}'
        navigate:
          - SUCCESS: json_path_query
          - FAILURE: on_failure
    - json_path_query:
        do:
          io.cloudslang.base.json.json_path_query:
            - json_object: '${json_array}'
            - json_path: $.prices..priceIncVat
        publish:
          - tariff_list: "${return_result.strip('[').strip(']')}"
        navigate:
          - SUCCESS: is_list_empty
          - FAILURE: on_failure
    - round_numbers:
        do:
          io.cloudslang.energy_project.easyenergy.round_numbers:
            - list: '${tariff_list}'
        publish:
          - tariff_list
          - table: "${'<table style=\"border-collapse:collapse;width:100%;font-family:Arial,sans-serif;font-size:13px;\">' + '<tr style=\"background-color:#0078D4;color:white;\"><th style=\"padding:8px;border:1px solid #ddd;\">Hour</th><th style=\"padding:8px;border:1px solid #ddd;\">Value</th></tr>' + ''.join('<tr style=\"background-color:%s;\"><td style=\"padding:6px 10px;border:1px solid #ddd;\">%02d:00 - %02d:00</td><td style=\"padding:6px 10px;border:1px solid #ddd;text-align:right;\">%s</td></tr>' % ('#f2f6fa' if i % 2 == 0 else '#ffffff', i, i+1, v.strip()) for i, v in enumerate(tariff_list.split(','))) + '</table>'}"
        navigate:
          - SUCCESS: get_lowest_tariff
          - FAILURE: on_failure
    - get_lowest_tariff:
        do:
          io.cloudslang.base.lists.sort_list:
            - list: '${tariff_list}'
            - delimiter: ','
        publish:
          - lowest_tariff: '${return_result.split(",")[0]}'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
    - is_list_empty:
        do:
          io.cloudslang.base.strings.string_equals:
            - first_string: '${tariff_list}'
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: round_numbers
  outputs:
    - tariff_list: '${tariff_list}'
    - lowest_tariff: '${lowest_tariff}'
    - table: '${table}'
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      is_list_empty:
        x: 440
        'y': 440
        navigate:
          1390f862-9d71-af7d-907f-354fb1c089f5:
            targetId: c2ceccf0-9c7d-0d45-3730-5b3bf301e570
            port: SUCCESS
      http_client_get:
        x: 80
        'y': 320
      json_path_query:
        x: 280
        'y': 440
      round_numbers:
        x: 280
        'y': 200
      get_lowest_tariff:
        x: 416
        'y': 112
        navigate:
          b826e965-0309-b216-b1b2-a79b11ac2bb9:
            targetId: c2ceccf0-9c7d-0d45-3730-5b3bf301e570
            port: SUCCESS
      create_iso_timestamp:
        x: 80
        'y': 80
    results:
      SUCCESS:
        c2ceccf0-9c7d-0d45-3730-5b3bf301e570:
          x: 680
          'y': 240
