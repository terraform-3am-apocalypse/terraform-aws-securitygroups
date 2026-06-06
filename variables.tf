variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# ================================================
# GENERIC SECURITY GROUP RULES
# User defines their own rules!
# Works for ANY project!
# ================================================

variable "security_groups" {
  description = "Map of security groups to create with their rules"
  type = map(object({
    description = string
    ingress_rules = list(object({
      description              = string
      from_port                = number
      to_port                  = number
      protocol                 = string
      cidr_blocks              = optional(list(string), [])
      referenced_security_group = optional(string, "")
    }))
  }))
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}