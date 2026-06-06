terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }
}

# ================================================
# CREATE SECURITY GROUPS
# Loops through whatever user defines
# Works for ANY project!
# ================================================

resource "aws_security_group" "this" {
  for_each = var.security_groups

  name        = "${var.project_name}-${each.key}-sg"
  description = each.value.description
  vpc_id      = var.vpc_id

  tags = merge(
    {
      Name        = "${var.project_name}-${each.key}-sg"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}

# ================================================
# INGRESS RULES
# Loops through all rules for each SG
# Handles both CIDR and SG references
# ================================================

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = {
    for item in flatten([
      for sg_name, sg in var.security_groups : [
        for idx, rule in sg.ingress_rules : {
          key                      = "${sg_name}-${idx}"
          sg_name                  = sg_name
          description              = rule.description
          from_port                = rule.from_port
          to_port                  = rule.to_port
          protocol                 = rule.protocol
          cidr_blocks              = rule.cidr_blocks
          referenced_security_group = rule.referenced_security_group
        }
      ]
    ]) : item.key => item
  }

  security_group_id = aws_security_group.this[each.value.sg_name].id
  description       = each.value.description
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.protocol

  # If cidr_blocks provided use that
  # Otherwise reference another security group
  cidr_ipv4                    = length(each.value.cidr_blocks) > 0 ? each.value.cidr_blocks[0] : null
  referenced_security_group_id = each.value.referenced_security_group != "" ? aws_security_group.this[each.value.referenced_security_group].id : null
}

# ================================================
# EGRESS RULE
# Allow all outbound for all security groups
# ================================================

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = var.security_groups

  security_group_id = aws_security_group.this[each.key].id
  description       = "Allow all outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}