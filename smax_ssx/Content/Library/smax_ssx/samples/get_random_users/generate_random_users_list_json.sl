namespace: smax_ssx.samples.get_random_users
flow:
  name: generate_random_users_list_json
  inputs:
    - number_of_users: '5'
    - nationality: 'nl,gb,us'
  workflow:
    - request_randomusers:
        do:
          io.cloudslang.base.http.http_client_get:
            - url: "${'https://randomuser.me/api/?format=json&nat='+nationality+'&results='+number_of_users}"
            - auth_type: anonymous
        publish:
          - json_result: '${return_result}'
          - table: "${'<table border=\"1\" style=\"border-collapse:collapse;width:100%;font-family:Arial;\"><tr style=\"background-color:#0078D4;color:white;\"><th>First Name</th><th>Last Name</th><th>Email Address</th><th>Username</th><th>Country</th><th>Telephone</th></tr>' + ''.join('<tr><td>' + p['name']['first'] + '</td><td>' + p['name']['last'] + '</td><td>' + p['email'] + '</td><td>' + p['login']['username'] + '</td><td>' + p['location']['country'] + '</td><td>' + p['phone'] + '</td></tr>' for p in __import__('json').loads(return_result)['results']) + '</table>'}"
        navigate:
          - SUCCESS: SUCCESS
          - FAILURE: on_failure
  outputs:
    - json_result: '${json_result}'
    - table: '${table}'
  results:
    - SUCCESS
    - FAILURE
extensions:
  graph:
    steps:
      request_randomusers:
        x: 240
        'y': 120
        navigate:
          454ab545-6624-95be-1580-663fe08b4704:
            targetId: cfc649b1-cd78-e3a2-1c10-f12c2a6df4ec
            port: SUCCESS
    results:
      SUCCESS:
        cfc649b1-cd78-e3a2-1c10-f12c2a6df4ec:
          x: 520
          'y': 280
