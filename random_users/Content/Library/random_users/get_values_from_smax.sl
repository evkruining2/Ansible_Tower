namespace: random_users
operation:
  name: get_values_from_smax
  inputs:
    - raw_json
  python_action:
    use_jython: false
    script: "import json\n\n\ndef execute(raw_json):\n    if isinstance(raw_json, dict):\n        data = raw_json\n    elif isinstance(raw_json, str) and raw_json.strip():\n        data = json.loads(raw_json)\n    else:\n        data = {}\n\n    entities = data.get(\"entities\") or []\n    user_options_raw = (\n        entities[0].get(\"properties\", {}).get(\"UserOptions\")\n        if entities\n        else None\n    )\n\n    if isinstance(user_options_raw, str) and user_options_raw.strip():\n        user_options = json.loads(user_options_raw)\n    elif isinstance(user_options_raw, dict):\n        user_options = user_options_raw\n    else:\n        user_options = {}\n\n    complex_props = user_options.get(\"complexTypeProperties\") or []\n    opt_props = complex_props[0].get(\"properties\", {}) if complex_props else {}\n\n    # Normalize values to strings for OO outputs while keeping full key-value map in result_json\n    normalized_props = {\n        k: (\"\" if v is None else (json.dumps(v) if isinstance(v, (dict, list)) else str(v)))\n        for k, v in opt_props.items()\n    }\n\n    values_list = list(normalized_props.values())\n\n    return {\n        \"result_json\": json.dumps(normalized_props),\n        \"all_values\": \"\\n\".join(values_list),\n    }"
  outputs:
    - result_json
    - all_values
  results:
    - SUCCESS

