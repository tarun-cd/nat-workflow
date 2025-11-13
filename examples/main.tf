# #########################################
# # PROVIDER CONFIGURATION
# #########################################

# provider "aws" {
#   region = local.region
# }

# locals {
#   name        = "app"
#   environment = "test"
#   region      = "us-east-1"
# }

# #########################################
# # VPC MODULE
# #########################################

# module "vpc" {
#   source      = "clouddrove/vpc/aws"
#   version     = "2.0.0"

#   name        = local.name
#   environment = local.environment
#   cidr_block  = "10.0.0.0/16"
# }

# #########################################
# # SUBNET MODULE (Public + Private)
# #########################################

# module "subnets" {
#   source  = "clouddrove/subnet/aws"
#   version = "2.0.0"

#   enable              = true
#   name                = local.name
#   environment         = local.environment
#   vpc_id              = module.vpc.vpc_id
#   type                = "public-private"
#   cidr_block          = module.vpc.vpc_cidr_block
#   igw_id              = module.vpc.igw_id
#   availability_zones  = ["${local.region}a", "${local.region}b"]
  
# }

# #########################################
# # SECURITY GROUP for NAT Instances
# #########################################

# module "nat_sg" {
#   source      = "clouddrove/security-group/aws"
#   version     = "2.0.0"

#   name        = "${local.name}-nat"
#   environment = local.environment
#   vpc_id      = module.vpc.vpc_id

#   new_sg_ingress_rules_with_cidr_blocks = [{
#     rule_count  = 1
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = module.subnets.private_subnet_cidrs
#     description = "Allow inbound traffic from private subnets."
#   }]

#   new_sg_egress_rules_with_cidr_blocks = [{
#     rule_count  = 1
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#     description = "Allow all outbound traffic."
#   }]
# }

# #########################################
# # MULTI-AZ NAT INSTANCE MODULE
# #########################################

# module "nat" {
#   source = "../" # path to your NAT module (root of repo)

#   name                        = local.name
#   environment                 = local.environment
#   vpc_id                      = module.vpc.vpc_id
#   azs                         = ["${local.region}a", "${local.region}b"]
#   public_subnets              = module.subnets.public_subnet_id
#   private_subnets_cidr_blocks = module.subnets.private_subnet_cidrs
#   private_route_table_ids       = module.subnets.private_route_tables_id
#   key_name                    = "test-nat"
#   instance_types              = ["t3.micro"]
#   ami_id                      = "ami-0c02fb55956c7d316" # Example AMI ID, replace with a valid one for your region
#   security_group_id           = module.nat_sg.security_group_id
# }
##############################################
# Provider + Locals
##############################################
##############################################
# PROVIDER + LOCALS
##############################################
provider "aws" {
  region = local.region
}

locals {
  name        = "app"
  environment = "test"
  region      = "us-east-1"
  azs         = ["${local.region}a", "${local.region}b"]
}

##############################################
# VPC MODULE
##############################################
module "vpc" {
  source  = "clouddrove/vpc/aws"
  version = "2.0.0"

  name        = local.name
  environment = local.environment
  cidr_block  = "10.0.0.0/16"
}

##############################################
# SUBNET MODULE (Public + Private)
##############################################
module "subnets" {
  source  = "clouddrove/subnet/aws"
  version = "2.0.0"

  enable             = true
  name               = local.name
  environment        = local.environment
  vpc_id             = module.vpc.vpc_id
  type               = "public-private"
  cidr_block         = module.vpc.vpc_cidr_block
  igw_id             = module.vpc.igw_id
  availability_zones = local.azs
}

##############################################
# NAT SECURITY GROUP
##############################################
module "nat_sg" {
  source  = "clouddrove/security-group/aws"
  version = "2.0.0"

  name        = "${local.name}-nat"
  environment = local.environment
  vpc_id      = module.vpc.vpc_id

  # Allow inbound from private subnets
  new_sg_ingress_rules_with_cidr_blocks = [{
    rule_count  = 1
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = module.subnets.private_subnet_cidrs
    description = "Allow inbound traffic from private subnets."
  }]

  # Allow outbound anywhere
  new_sg_egress_rules_with_cidr_blocks = [{
    rule_count  = 1
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic."
  }]
}

##############################################
# NAT INSTANCE MODULE (ASG + NO EIP)
##############################################
module "nat" {
  source = "../" # path to your NAT instance module root

  name        = local.name
  environment = local.environment
  vpc_id      = module.vpc.vpc_id
    region = local.region
  # Zonal setup
  azs = local.azs

  # Subnets from subnet module
  public_subnets              = module.subnets.public_subnet_id
  private_subnets_cidr_blocks = module.subnets.private_subnet_cidrs
  private_route_table_ids     = module.subnets.private_route_tables_id

  # EC2 config
  key_name          = "test-nat"
  instance_types    = ["t3.micro"]
  ami_id            = "ami-0c02fb55956c7d316" # Amazon Linux 2 (us-east-1)
  security_group_id = module.nat_sg.security_group_id
}
