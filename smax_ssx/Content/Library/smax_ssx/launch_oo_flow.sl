namespace: smax_ssx
flow:
  name: launch_oo_flow
  workflow:
    - Do_Nothing:
        do_external:
          ddd79f22-8b1e-4605-88d5-d912bb2da2b9: []
        navigate:
          - success: SUCCESS
  results:
    - SUCCESS
extensions:
  graph:
    steps:
      Do_Nothing:
        x: 120
        'y': 200
        navigate:
          a14b8fa9-7680-4153-6b48-dc63072c8327:
            targetId: 5dfefcde-1266-06d6-949c-460cca8c0ad5
            port: success
    results:
      SUCCESS:
        5dfefcde-1266-06d6-949c-460cca8c0ad5:
          x: 440
          'y': 200
