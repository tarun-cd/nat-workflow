#########################################
# MULTI-AZ NAT INSTANCE MODULE (No EIP)
#########################################

module "labels" {
  source      = "clouddrove/labels/aws"
  version     = "1.3.0"
  name        = var.name
  environment = var.environment
  managedby   = var.managedby
  label_order = var.label_order
}

locals {
  az_map = {
    for idx, az in var.azs : az => {
      public_subnet             = var.public_subnets[idx]
      private_route_table_id    = var.private_route_table_ids[idx]
      private_subnet_cidr_block = var.private_subnets_cidr_blocks[idx]
    }
  }
}

#########################################
# IAM Role + Instance Profile
#########################################

resource "aws_iam_role" "nat_role" {
  name_prefix = "${var.name}-nat-role-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "nat_ssm" {
  role       = aws_iam_role.nat_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "nat_profile" {
  name_prefix = "${var.name}-nat-profile-"
  role        = aws_iam_role.nat_role.name
}

########################################
# Network Interface per AZ
########################################

resource "aws_network_interface" "nat_eni" {
  for_each          = local.az_map
  subnet_id         = each.value.public_subnet
  description       = "NAT ENI for ${each.key}"
  source_dest_check = false
  security_groups   = [var.security_group_id]
}

#########################################
# Launch Template (Public IP auto-assigned)
#########################################
resource "aws_launch_template" "nat_lt" {
  for_each      = local.az_map
  name_prefix   = "${var.name}-nat-${each.key}-"
  image_id      = var.ami_id
  instance_type = var.instance_types[0]
  key_name      = var.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.nat_profile.name
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  network_interfaces {
    network_interface_id = aws_network_interface.nat_eni[each.key].id
    device_index         = 0
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    eni_id       = aws_network_interface.nat_eni[each.key].id
    runonce      = "${path.module}/runonce.sh"
    snat         = "${path.module}/snat.sh"
    snat_service = "${path.module}/snat.service"
    region       = var.region
  }))

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }
}

#########################################
# Auto Scaling Group per AZ
#########################################

resource "aws_autoscaling_group" "nat_asg" {
  for_each             = local.az_map
  name_prefix          = "${var.name}-nat-${each.key}-"
  desired_capacity     = 1
  min_size             = 1
  max_size             = 1
  vpc_zone_identifier  = [each.value.public_subnet]
  health_check_type    = "EC2"
  termination_policies = ["OldestInstance"]

  launch_template {
    id      = aws_launch_template.nat_lt[each.key].id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.name}-nat-${each.key}"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

#########################################
# Route table update for each AZ
#########################################

resource "aws_route" "nat_routes" {
  for_each               = local.az_map
  route_table_id         = each.value.private_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = aws_network_interface.nat_eni[each.key].id
}
