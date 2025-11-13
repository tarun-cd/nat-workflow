##############################################
# OUTPUTS
##############################################
output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnets" {
  value = module.subnets.public_subnet_id
}

output "private_subnets" {
  value = module.subnets.private_subnet_id
}

output "nat_asg_names" {
  value = module.nat.nat_instance_asg_names
}
