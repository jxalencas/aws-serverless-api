# variables.tf
# Root variables for project name and AWS region

variable "project_name" {
  description = "Project name used for resource naming."
  type        = string
  default     = "hello-api"
}

variable "region" {
  description = "AWS region to deploy resources in."
  type        = string
  default     = "us-east-1"
}
