variable "network_manager_routing_rules" {
  description = <<EOT
Map of network_manager_routing_rules, attributes below
Required:
    - name
    - rule_collection_id
    - destination (block):
        - address (required)
        - type (required)
    - next_hop (block):
        - address (optional)
        - type (required)
Optional:
    - description
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name               = string
    rule_collection_id = string
    description        = optional(string)
    destination = object({
      address = string
      type    = string
    })
    next_hop = object({
      address = optional(string)
      type    = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.network_manager_routing_rules : (
        can(regex("^[a-zA-Z0-9\\_\\.\\-]{1,64}$", v.name))
      )
    ])
    error_message = "`name` must be between 1 and 64 characters long and can only contain letters, numbers, underscores(_), periods(.), and hyphens(-)."
  }
  validation {
    condition = alltrue([
      for k, v in var.network_manager_routing_rules : (
        length(v.destination.address) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.network_manager_routing_rules : (
        contains(["AddressPrefix", "ServiceTag"], v.destination.type)
      )
    ])
    error_message = "must be one of: \"AddressPrefix\", \"ServiceTag\""
  }
  validation {
    condition = alltrue([
      for k, v in var.network_manager_routing_rules : (
        contains(["Internet", "NoNextHop", "VirtualAppliance", "VirtualNetworkGateway", "VnetLocal"], v.next_hop.type)
      )
    ])
    error_message = "must be one of: \"Internet\", \"NoNextHop\", \"VirtualAppliance\", \"VirtualNetworkGateway\", \"VnetLocal\""
  }
  validation {
    condition = alltrue([
      for k, v in var.network_manager_routing_rules : (
        v.description == null || (length(v.description) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

