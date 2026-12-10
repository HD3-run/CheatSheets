variable "name_prefix" {
  description = "Prefix used for names in this environment."
  type        = string
}

variable "vpc_cidr" {
  description = "Environment-allocated IPv4 /16."
  type        = string
}

variable "availability_zone_ids" {
  description = "Ordered list of available AZ IDs; list order determines subnet CIDR assignment."
  type        = list(string)

  validation {
    condition     = length(var.availability_zone_ids) >= 2 && length(var.availability_zone_ids) <= 3 && length(distinct(var.availability_zone_ids)) == length(var.availability_zone_ids)
    error_message = "availability_zone_ids must contain 2 or 3 distinct Availability Zone IDs."
  }
}

variable "tags" {
  description = "Tags applied to network resources."
  type        = map(string)
}
