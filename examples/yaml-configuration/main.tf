terraform {
  required_providers {
    hexagate = {
      source  = "registry.terraform.io/smartcontracts/hexagate"
      version = "~> 0.4.1"
    }
  }
}

provider "hexagate" {
  api_token = var.hexagate_api_token
  api_url   = var.hexagate_api_url
}

locals {
  # Load constants for ID mappings and thresholds
  constants = yamldecode(file("${path.module}/config/common/constants.yaml"))

  # Load notification channels with template variables
  channels = yamldecode(
    templatefile(
      "${path.module}/config/common/channels.yaml",
      {
        SLACK_WEBHOOK_URL = var.slack_webhook_url
      }
    )
  ).channels

  # Load application configuration  
  app_config = yamldecode(file("${path.module}/config/config.yaml"))

  # Process monitors by injecting config into monitor templates
  processed_monitors = {
    for name, monitor in yamldecode(
      templatefile(
        "${path.module}/config/monitors.yaml",
        {
          cfg = local.app_config
        }
      )
    ).monitors : name => templatefile(
      "${path.module}/config/common/templates/${monitor.template}.tpl",
      merge(
        monitor,
        { cfg = local.app_config }
      )
    )
  }

  # Parse processed monitor YAML and resolve references
  monitors = {
    for name, monitor_yaml in local.processed_monitors : name => {
      description = yamldecode(monitor_yaml).description
      monitor_id  = local.constants.monitor_ids[yamldecode(monitor_yaml).monitor_id]
      entities    = try(yamldecode(monitor_yaml).entities, [])
      monitor_rules = [
        for rule in yamldecode(monitor_yaml).monitor_rules : {
          name                = rule.name
          type                = rule.type
          threshold           = local.constants.thresholds[rule.threshold]
          notification_period = local.constants.event_types[rule.event_type]
          categories          = [for cat in rule.categories : local.constants.categories[cat]]
          channels            = rule.channels
        }
      ]
      params = merge(yamldecode(monitor_yaml).params, {
        severity = local.constants.thresholds[yamldecode(monitor_yaml).params.severity]
      })
    }
  }
}

resource "hexagate_monitor" "monitors" {
  for_each    = local.monitors
  name        = each.key
  description = each.value.description
  monitor_id  = each.value.monitor_id
  disabled    = false

  dynamic "entities" {
    for_each = each.value.entities
    content {
      entity_type = entities.value.entity_type
      params      = jsonencode(entities.value.params)
    }
  }

  dynamic "monitor_rules" {
    for_each = each.value.monitor_rules
    content {
      name                = monitor_rules.value.name
      type                = monitor_rules.value.type
      notification_period = monitor_rules.value.notification_period
      threshold           = monitor_rules.value.threshold
      categories          = monitor_rules.value.categories

      dynamic "channels" {
        for_each = toset(monitor_rules.value.channels)
        content {
          name   = channels.value
          id     = local.channels[channels.value].id
          params = jsonencode(local.channels[channels.value].params)
        }
      }
    }
  }

  params = jsonencode(each.value.params)
}
