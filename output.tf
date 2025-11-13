#########################################
# Outputs
#########################################

output "nat_instance_asg_names" {
  value = { for k, v in aws_autoscaling_group.nat_asg : k => v.name }
}

output "nat_instance_subnets" {
  value = [for k, v in local.az_map : v.public_subnet]
}
