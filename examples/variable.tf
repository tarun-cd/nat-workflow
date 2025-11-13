variable "environment" {
  description = "The environment for the resources (e.g., dev, staging, prod)"
  type        = string
}

variable "managedby" {
  description = "The entity managing the resources (e.g., team name, tool name)"
  type        = string
  default     = "Terraform"
  
}

variable "label_order" {
  description = "The order of labels to apply (e.g., ['Name', 'Environment', 'ManagedBy'])"
  type        = list(string)
  default     = ["Name", "Environment", "ManagedBy"]
  
}

variable "repository" {
  description = "The repository URL or identifier for tracking purposes"
  type        = string
  default     = "github.com/clouddrove/terraform-nat-instance"
  
}

