# Terraform AWS Security Group Module

A generic Terraform module to create Security Groups
for 3-tier architecture with proper traffic rules.

## Security Rules


## Usage

```hcl
module "security_group" {
  source  = "terraform-3am-apocalypse/security-group/aws"
  version = "1.0.0"

  vpc_id       = module.vpc.vpc_id
  project_name = "three-tier"
  environment  = "prod"

  web_tier_port = 80
  app_tier_port = 4000
  db_tier_port  = 3306
  https_port    = 443

  tags = {
    Project = "three-tier-architecture"
  }
}