variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 Instance Type (Free Tier)"
  type        = string
  default     = "t2.micro"
}

variable "instance_count" {
  description = "Number of EC2 web servers"
  type        = number
  default     = 2

  validation {
    condition     = var.instance_count >= 2
    error_message = "High availability ke liye kam az kam 2 instances zaroori hain."
  }
}

variable "my_ip" {
  description = "Public IP in CIDR format (e.g., 1.2.3.4/32)"
  type        = string
}
