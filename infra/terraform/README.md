# nullcanvas AWS stack (Terraform)

Reproducible definition of the original AWS deployment — VPC, ALB, ECS Fargate,
and RDS Postgres. Production now runs on Cloud Run + Neon + R2; this exists to
**stand the AWS stack up on demand for a demo and tear it back down**, so it
costs ₹0 while not applied.

## What it creates

- VPC with two public subnets across two AZs, an internet gateway (no NAT)
- Three security groups; **RDS accepts Postgres only from the ECS tasks**
- Application Load Balancer (HTTP :80) → Fargate task on :2399
- ECS Fargate cluster + service running the app image from ECR
- RDS Postgres (private), optionally restored from a snapshot

## Prerequisites

- `brew install terraform`
- AWS admin credentials (`aws configure`, or a profile) — the read-only key is
  not enough to create resources
- The app image present in ECR (see `container_image` in tfvars)

## Use

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars   # fill in secrets
terraform init
terraform plan       # review — creates ~15 resources
terraform apply      # stand the stack up; prints app_url
# ... demo against the ALB app_url ...
terraform destroy    # tear it all down, back to ₹0
```

## Notes

- `container_image` must be an image that exists in ECR. The ECR repo itself is
  intentionally **not** managed here, so `destroy` never deletes your images.
- Set `db_snapshot_identifier` to bring the stack up **with data**; otherwise the
  app starts against an empty DB and builds the schema via Hibernate.
- HTTP only. Add an ACM certificate + HTTPS listener when attaching a domain.
- State is local (`terraform.tfstate`) and gitignored because it can hold
  secrets. For team use, move it to an S3 backend.
