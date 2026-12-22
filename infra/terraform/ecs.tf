# ECS Fargate cluster + service. The container's DB connection env (NEON_*) is
# pointed at the RDS instance created above; all other secrets come from app_env.
# (The app reads NEON_* purely as Postgres connection details, so pointing them
# at RDS is correct — it is just another Postgres.)

resource "aws_ecs_cluster" "main" {
  name = "${var.project}-cluster"
}

resource "aws_cloudwatch_log_group" "app" {
  name_prefix       = "/ecs/${var.project}-"
  retention_in_days = 7
}

locals {
  db_env = {
    NEON_HOST     = aws_db_instance.main.address
    NEON_DB       = var.db_name
    NEON_USERNAME = var.db_username
    NEON_PASSWORD = var.db_password
  }

  container_env = merge(local.db_env, var.app_env)
}

resource "aws_ecs_task_definition" "app" {
  family                   = "${var.project}-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.ecs_execution.arn

  container_definitions = jsonencode([{
    name         = var.project
    image        = var.container_image
    essential    = true
    portMappings = [{ containerPort = var.container_port, protocol = "tcp" }]
    environment  = [for k, v in local.container_env : { name = k, value = v }]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.app.name
        "awslogs-region"        = var.region
        "awslogs-stream-prefix" = "app"
      }
    }
  }])
}

resource "aws_ecs_service" "app" {
  name            = var.project
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.public[*].id
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = var.project
    container_port   = var.container_port
  }

  # The listener must exist before the service can register targets.
  depends_on = [aws_lb_listener.http]
}
