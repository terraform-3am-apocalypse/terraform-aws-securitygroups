output "security_group_ids" {
  description = "Map of security group name to ID"
  value = {
    for sg_name, sg in aws_security_group.this :
    sg_name => sg.id
  }
}

output "security_group_arns" {
  description = "Map of security group name to ARN"
  value = {
    for sg_name, sg in aws_security_group.this :
    sg_name => sg.arn
  }
}