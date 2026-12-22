# Postgres. Private (no public IP), reachable only via the RDS security group
# from the ECS tasks. Set db_snapshot_identifier to stand the stack up WITH data
# (e.g. the final snapshot taken at AWS teardown); leave null for an empty DB
# that the app populates via Hibernate ddl-auto.

resource "aws_db_subnet_group" "main" {
  name_prefix = "${var.project}-"
  subnet_ids  = aws_subnet.public[*].id

  tags = { Name = "${var.project}-db-subnets" }
}

resource "aws_db_instance" "main" {
  identifier_prefix = "${var.project}-"

  engine         = "postgres"
  engine_version = var.db_engine_version
  instance_class = var.db_instance_class

  allocated_storage = var.db_allocated_storage
  storage_type      = "gp2"

  # When restoring from a snapshot, name/username come from the snapshot itself.
  db_name             = var.db_snapshot_identifier == null ? var.db_name : null
  username            = var.db_snapshot_identifier == null ? var.db_username : null
  password            = var.db_password
  snapshot_identifier = var.db_snapshot_identifier

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  publicly_accessible     = false

  # Demo stack: fast create/destroy, no lingering snapshots.
  skip_final_snapshot = true
  apply_immediately   = true

  tags = { Name = "${var.project}-rds" }
}
