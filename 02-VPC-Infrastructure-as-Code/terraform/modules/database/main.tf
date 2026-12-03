resource "aws_db_subnet_group" "this" {
  name        = "${var.project_name}-${var.environment}-db-subnets"
  description = "Private database subnets across two Availability Zones"
  subnet_ids  = var.subnet_ids

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-db-subnets"
  })
}

resource "aws_db_instance" "this" {
  identifier = "${var.project_name}-${var.environment}-postgres"

  engine         = "postgres"
  instance_class = var.instance_class

  db_name  = var.database_name
  username = var.master_username
  port     = 5432

  manage_master_user_password = true

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.database_security_group_id]

  publicly_accessible = false
  multi_az            = false

  backup_retention_period   = 7
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot     = true

  deletion_protection = true
  skip_final_snapshot = false

  final_snapshot_identifier = "${var.project_name}-${var.environment}-postgres-final"

  apply_immediately = false

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-postgres"
  })
}