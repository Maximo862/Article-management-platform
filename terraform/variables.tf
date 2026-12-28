variable "vpc_cidr" {
  type = string
}
variable "public_subnets" {
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "private_subnets" {
  type = map(object({
    cidr = string
    az   = string
  }))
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

variable "alert_email" {
  type = string
}