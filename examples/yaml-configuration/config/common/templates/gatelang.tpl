monitor_id: GATE
description: "${description}"
monitor_rules:
%{ for severity_key in keys(channels) ~}
  - name: "${severity_key} Notifications"
    type: "notification"
    threshold: "${severity_key}"
    event_type: "${event_type}"
    categories: [INVARIANT]
    channels: ${jsonencode(channels[severity_key])}
%{ endfor ~}
params:
  type: 13
  params: ${jsonencode(params)}
  severity: "${severity}"
  chain_id: ${chain_id}
  custom_chain: false
  custom_rpc_url: null
  time_range_from: null
  time_range_to: null
  gate: "${replace(replace(file("gatelang/programs/${program}"), "\"", "\\\""), "\n", "\n\n")}"
