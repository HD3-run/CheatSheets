resource "aws_db_parameter_group" "app" {
  name_prefix = "${local.name_prefix}-postgres-"
  family      = "postgres16"
  description = "Require TLS for PostgreSQL client connections."

  parameter {
    name         = "rds.force_ssl"
    value        = "1"
    apply_method = "immediate"
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = local.common_tags
}

resource "aws_db_subnet_group" "app" {
  name        = "${local.name_prefix}-db"
  subnet_ids  = module.network.database_subnet_ids
  description = "Private database subnets across the selected Availability Zones."

  tags = local.common_tags
}

resource "aws_db_instance" "app" {
  identifier                  = "${local.name_prefix}-db"
  engine                      = "postgres"
  engine_version              = var.db_engine_version
  instance_class              = var.db_instance_class
  allocated_storage           = var.db_allocated_storage
  max_allocated_storage       = var.db_max_allocated_storage
  storage_type                = "gp3"
  storage_encrypted           = true
  parameter_group_name        = aws_db_parameter_group.app.name
  db_name                     = var.db_name
  username                    = var.db_master_username
  manage_master_user_password = true
  port                        = 5432

  db_subnet_group_name   = aws_db_subnet_group.app.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false
  multi_az               = local.is_production

  backup_retention_period    = var.db_backup_retention_days
  backup_window              = "03:00-03:30"
  maintenance_window         = "sun:04:00-sun:05:00"
  copy_tags_to_snapshot      = true
  auto_minor_version_upgrade = true
  apply_immediately          = false

  deletion_protection       = local.is_production
  skip_final_snapshot       = !local.is_production
  final_snapshot_identifier = local.is_production ? var.final_snapshot_identifier : null

  tags = local.common_tags

  lifecycle {
    precondition {
      condition     = !local.is_production || var.final_snapshot_identifier != null
      error_message = "Production requires a unique final_snapshot_identifier before the database can be deleted."
    }

    precondition {
      condition     = var.db_max_allocated_storage >= var.db_allocated_storage
      error_message = "db_max_allocated_storage must be greater than or equal to db_allocated_storage."
    }
  }
}
