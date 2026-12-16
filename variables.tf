variable "container_registry_webhooks" {
  description = <<EOT
Map of container_registry_webhooks, attributes below
Required:
    - actions
    - location
    - name
    - registry_name
    - resource_group_name
    - service_uri
Optional:
    - custom_headers
    - scope
    - status
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    actions             = set(string)
    location            = string
    name                = string
    registry_name       = string
    resource_group_name = string
    service_uri         = string
    custom_headers      = optional(map(string))
    scope               = optional(string)
    status              = optional(string)
    tags                = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        can(regex("^[a-zA-Z0-9]{5,50}$", v.name))
      )
    ])
    error_message = "alpha numeric characters only are allowed and between 5 and 50 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        (can(regex("^[a-zA-Z0-9]+$", v.registry_name))) && (length(v.registry_name) >= 5 && length(v.registry_name) <= 50)
      )
    ])
    error_message = "all of: alpha numeric characters only are allowed; must be between 5 and 50 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        can(regex("^https?://[^\\s]+$", v.service_uri))
      )
    ])
    error_message = "must start with http:// or https:// and must not contain whitespaces"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        v.status == null || (contains(["disabled", "enabled"], v.status))
      )
    ])
    error_message = "must be one of: \"disabled\", \"enabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        alltrue([for x in v.actions : contains(["chart_delete", "chart_push", "delete", "push", "quarantine"], x)])
      )
    ])
    error_message = "must be one of: \"chart_delete\", \"chart_push\", \"delete\", \"push\", \"quarantine\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_webhooks : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

