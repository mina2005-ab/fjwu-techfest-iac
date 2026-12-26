terraform {
  backend "s3" {
    bucket = "fjwu-techfest-tfstate-minahil2026"
    key    = "techfest/terraform.tfstate"
    region = "ap-south-1"
  }
}

provider "aws" {
  region = var.aws_region
}

# Task 2: VPC, Subnets, IGW, Route Table
resource "aws_vpc" "techfest_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "TechFest-VPC" }
}

resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true
  tags                    = { Name = "TechFest-Public-Subnet-1" }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true
  tags                    = { Name = "TechFest-Public-Subnet-2" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.techfest_vpc.id
  tags   = { Name = "TechFest-IGW" }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.techfest_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "TechFest-Public-RT" }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_rt.id
}

# Task 3: Security Group
resource "aws_security_group" "web_sg" {
  name        = "techfest-web-sg"
  description = "Allow SSH from CloudShell IP and HTTP from anywhere"
  vpc_id      = aws_vpc.techfest_vpc.id

  ingress {
    description = "SSH from CloudShell IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "TechFest-SG" }
}

# Fetch latest Ubuntu 22.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Task 4: EC2 Instances
resource "aws_instance" "web_servers" {
  count                  = var.instance_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = count.index % 2 == 0 ? aws_subnet.public_1.id : aws_subnet.public_2.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = "techfest-key"

  tags = {
    Name        = "TechFest-Server-${count.index + 1}"
    Environment = "TechFest"
  }
}

# Task 8: Application Load Balancer
resource "aws_lb" "techfest_alb" {
  name               = "techfest-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.web_sg.id]
  subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id]
}

resource "aws_lb_target_group" "techfest_tg" {
  name     = "techfest-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.techfest_vpc.id
}

resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.techfest_alb.arn
  port              = "80"
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.techfest_tg.arn
  }
}

resource "aws_lb_target_group_attachment" "attach" {
  count            = var.instance_count
  target_group_arn = aws_lb_target_group.techfest_tg.arn
  target_id        = aws_instance.web_servers[count.index].id
  port             = 80
}
