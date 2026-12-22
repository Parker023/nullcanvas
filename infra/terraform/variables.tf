variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-south-1"
}

variable "project" {
  description = "Name prefix applied to all resources."
  type        = string
  default     = "nullcanvas"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

# ---- Application container ----

variable "container_image" {
  description = "ECR image URI for the app, e.g. <acct>.dkr.ecr.<region>.amazonaws.com/nullcanvas:<tag>."
  type        = string
}

variable "container_port" {
  description = "Port the app listens on inside the container."
  type        = number
  default     = 2399
}

variable "task_cpu" {
  description = "Fargate task CPU units (512 = 0.5 vCPU)."
  type        = string
  default     = "512"
}

variable "task_memory" {
  description = "Fargate task memory (MiB)."
  type        = string
  default     = "1024"
}

variable "desired_count" {
  description = "Number of ECS tasks to run."
  type        = number
  default     = 1
}

# ---- Database ----

variable "db_name" {
  description = "Initial database name (ignored when restoring from a snapshot)."
  type        = string
  default     = "nullcanvas"
}

variable "db_username" {
  description = "Master username (ignored when restoring from a snapshot)."
  type        = string
  default     = "nullcanvas"
}

variable "db_password" {
  description = "Master password. Set in a gitignored terraform.tfvars."
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_engine_version" {
  description = "Postgres engine version."
  type        = string
  default     = "18.3"
}

variable "db_allocated_storage" {
  description = "RDS storage in GiB."
  type        = number
  default     = 20
}

variable "db_snapshot_identifier" {
  description = "Optional RDS snapshot to restore from (gives a stack with data). Null = fresh empty DB."
  type        = string
  default     = null
}

# ---- App secrets (injected as container env alongside the DB connection) ----

variable "app_env" {
  description = "Non-DB app env/secrets (R2_*, OAuth, RESEND_API_KEY, JWT_SECRET). Set in terraform.tfvars."
  type        = map(string)
  default     = {}
  sensitive   = true
}
