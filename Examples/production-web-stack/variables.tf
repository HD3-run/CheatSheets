variable "aws_region" {
  description = "AWS region for this environment."
  type        = string
}

variable "expected_aws_account_id" {
  description = "12-digit AWS account ID Terraform is allowed to modify."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.expected_aws_account_id))
    error_message = "expected_aws_account_id must be a 12-digit AWS account ID."
  }
}

variable "environment" {
  description = "Environment name; each environment must use a unique CIDR and backend key."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging, or prod."
  }
}

variable "app_name" {
  description = "Short lowercase name used in resource names."
  type        = string
  default     = "web"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,10}$", var.app_name))
    error_message = "app_name must be 1-11 lowercase letters, digits, or hyphens, beginning with a letter."
  }
}

variable "vpc_cidr" {
  description = "Organization-allocated, non-overlapping IPv4 /16 for this environment."
  type        = string

  validation {
    condition = can(cidrnetmask(var.vpc_cidr)) ? (
      cidrnetmask(var.vpc_cidr) == "255.255.0.0" &&
      cidrhost(var.vpc_cidr, 0) == split("/", var.vpc_cidr)[0]
    ) : false
    error_message = "vpc_cidr must be a canonical IPv4 /16 allocated to this environment."
  }
}

variable "availability_zone_ids" {
  description = "Ordered, stable list of 2-3 available AZ IDs. Keep this order stable because it determines subnet CIDR assignments."
  type        = list(string)

  validation {
    condition     = length(var.availability_zone_ids) >= 2 && length(var.availability_zone_ids) <= 3 && length(distinct(var.availability_zone_ids)) == length(var.availability_zone_ids)
    error_message = "availability_zone_ids must contain 2 or 3 distinct Availability Zone IDs."
  }
}

variable "domain_name" {
  description = "FQDN for the application, such as app.example.com."
  type        = string
}

variable "hosted_zone_name" {
  description = "Name of an existing public Route 53 hosted zone, such as example.com."
  type        = string
}

variable "app_instance_type" {
  description = "EC2 instance type for the web application."
  type        = string
  default     = "t3.small"
}

variable "app_min_size" {
  description = "Minimum number of healthy application instances."
  type        = number
  default     = 2

  validation {
    condition     = var.app_min_size >= 2 && var.app_min_size == floor(var.app_min_size)
    error_message = "app_min_size must be an integer of at least 2."
  }
}

variable "app_desired_capacity" {
  description = "Initial desired application capacity; autoscaling may change it."
  type        = number
  default     = 2

  validation {
    condition     = var.app_desired_capacity >= 2 && var.app_desired_capacity == floor(var.app_desired_capacity)
    error_message = "app_desired_capacity must be an integer of at least 2."
  }
}

variable "app_max_size" {
  description = "Maximum number of application instances for target tracking."
  type        = number
  default     = 6

  validation {
    condition     = var.app_max_size >= 2 && var.app_max_size == floor(var.app_max_size)
    error_message = "app_max_size must be an integer of at least 2."
  }
}

variable "db_instance_class" {
  description = "RDS instance class. Select and test a class for the workload and region."
  type        = string
  default     = "db.t4g.medium"
}

variable "db_engine_version" {
  description = "Approved PostgreSQL 16.x engine version available in the selected region."
  type        = string
  default     = "16.6"

  validation {
    condition     = startswith(var.db_engine_version, "16.")
    error_message = "This example uses the postgres16 parameter group family; update both if changing the PostgreSQL major version."
  }
}

variable "db_allocated_storage" {
  description = "Initial encrypted RDS storage in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.db_allocated_storage >= 20 && var.db_allocated_storage == floor(var.db_allocated_storage)
    error_message = "db_allocated_storage must be an integer of at least 20 GiB for this PostgreSQL example."
  }
}

variable "db_max_allocated_storage" {
  description = "Upper bound for RDS storage autoscaling in GiB."
  type        = number
  default     = 200

  validation {
    condition     = var.db_max_allocated_storage >= 20 && var.db_max_allocated_storage == floor(var.db_max_allocated_storage)
    error_message = "db_max_allocated_storage must be an integer of at least 20 GiB."
  }
}

variable "db_backup_retention_days" {
  description = "Automated RDS backup retention (1-35 days)."
  type        = number
  default     = 7

  validation {
    condition     = var.db_backup_retention_days == floor(var.db_backup_retention_days) && var.db_backup_retention_days >= 1 && var.db_backup_retention_days <= 35
    error_message = "db_backup_retention_days must be between 1 and 35."
  }
}

variable "db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "appdb"
}

variable "db_master_username" {
  description = "RDS master username; the password is managed by RDS/Secrets Manager."
  type        = string
  default     = "app_admin"
}

variable "final_snapshot_identifier" {
  description = "Unique RDS final snapshot identifier to use when deleting the database."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.final_snapshot_identifier == null ? true : can(regex("^[a-z][a-z0-9-]*$", var.final_snapshot_identifier))
    error_message = "final_snapshot_identifier must start with a lowercase letter and contain only lowercase letters, digits, or hyphens."
  }
}
