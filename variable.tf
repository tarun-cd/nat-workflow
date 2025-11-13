variable "name" { 
    type = string 
    }


variable "instance_types" {
  type    = list(string)
  default = ["t3.small", "t3a.small"]
}

variable "use_spot_instance" {
  type    = bool
  default = true
}
variable "enabled" {
  type    = bool
  default = true
}
variable "key_name" {
  type    = string
  default = ""
}
variable "root_volume_size" {
  type    = number
  default = 8
}
variable "root_volume_type" {
  type    = string
  default = "gp3"
}
variable "ssm_policy_arn" {
  type    = string
  default = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
variable "extra_tags" {
  type    = map(string)
  default = {}
}

variable "public_subnets" {
  type = list(string)
}
variable "private_route_table_ids" {
  type = list(string)
}
variable "private_subnets_cidr_blocks" {
  type = list(string)
}

variable "common_tags" {
  type = map(string)
  default = {
    ManagedBy = "Terraform"
  }
}
variable "environment" {
  description = "The environment for the resources (e.g., dev, staging, prod)"
  type        = string
}

variable "ami_id" {
  description = "The AMI ID to use for the NAT instances"
  type        = string
}
variable "repository" {
  type        = string
  default     = "https://github.com/clouddrove/terraform-aws-subnet"
  description = "Terraform current module repo"

  validation {
    # regex(...) fails if it cannot find a match
    condition     = can(regex("^https://", var.repository))
    error_message = "The module-repo value must be a valid Git repo link."
  }
}

variable "managedby" {
  type        = string
  default     = "hello@clouddrove.com"
  description = "ManagedBy, eg 'CloudDrove'."
}

variable "label_order" {
  type        = list(any)
  default     = ["name", "environment"]
  description = "Label order, e.g. `name`,`Environment`."
}

variable "region" {
  description = "AWS region for NAT instance setup"
  type        = string
}




variable "azs" {
  description = "List of availability zones"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC ID where NAT instances will run"
  type        = string
}






variable "security_group_id" {
  description = "The ID of the security group to associate with the NAT instance."
  type        = string
}
