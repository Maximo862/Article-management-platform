variable "target_group_arn" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "alb_security_group_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "mongodb_secret_arn" {
  type = string
}

variable "auth_secret_arn" {
  type = string
}

variable "mongodb_db_name" {
  type = string
}

variable "backend_url" {
  type = string
}
variable "client_origin" {
  type = string
}

variable "desired_count" {
  type = number
}