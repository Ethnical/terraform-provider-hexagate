# YAML Configuration Pattern Example

This example demonstrates a YAML-driven approach for managing Hexagate monitors with Terraform. This pattern allows you to define monitors using structured configuration files that get processed and transformed into Terraform resources.

## Directory Structure

```txt
.
├── main.tf                           # Terraform configuration that processes YAML files
├── variables.tf                      # Input variables
├── config/
│   ├── config.yaml                   # Application-specific configuration
│   ├── monitors.yaml                 # Monitor definitions (references config.yaml)
│   └── common/
│       ├── constants.yaml            # Monitor IDs, thresholds, categories, event types
│       ├── channels.yaml             # Notification channel definitions
│       └── templates/
│           └── gatelang.tpl          # Template for Gatelang-based monitors
└── gatelang/
    └── programs/
        └── eth_balance_below.gate    # Custom monitoring logic
```

## How It Works

1. **Configuration Flow**: `config.yaml` → `monitors.yaml` → `templates/*.tpl` → Terraform resources
2. **Template Processing**: Monitor definitions use templates that get processed with your application config
3. **Constant Resolution**: Human-readable names get resolved to numeric IDs
4. **Custom Logic**: Gatelang programs define the actual monitoring conditions

## Key Components

### Constants (`config/common/constants.yaml`)

Maps human-readable names to the numeric IDs required by the Hexagate API:

- `monitor_ids`: Different types of monitors (GATE, BALANCE_CHANGED, etc.)
- `thresholds`: Severity levels (INFO, LOW, MEDIUM, HIGH, CRITICAL)
- `categories`: Alert categories (GOVERNANCE, CYBER, FINANCIAL_TECH, etc.)
- `event_types`: How often alerts trigger (SINGULAR, CONTINUOUS)

### Channels (`config/common/channels.yaml`)

Defines notification channels with templated secrets. Currently supports Slack webhooks and other notification types.

### Monitor Definitions (`config/monitors.yaml`)

Defines monitors that reference your application config and use templates for consistent structure.

### Templates (`config/common/templates/gatelang.tpl`)

Reusable templates that generate the final monitor configuration. The Gatelang template supports Gatelang custom monitors, Gatelang monitors can be used for pretty much any monitoring you could imagine.

## Notification Channel Management

**Important**: Notification channels are currently managed manually. To set up channels:

1. Create channels in the Hexagate dashboard or via API
2. Check the API response or network requests to find the channel ID
3. Add the channel configuration to `config/common/channels.yaml` with the correct ID

This manual approach works well since notification channels are typically set up once and rarely changed. If there's demand for managing channels as Terraform resources, channel resource support could be added to the provider.
