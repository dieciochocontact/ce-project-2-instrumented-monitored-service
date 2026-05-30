terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# IAM Role para EC2
resource "aws_iam_role" "observability" {
  name = "project2-observability-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

# Permisos CloudWatch
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  role       = aws_iam_role.observability.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}

# Instance Profile
resource "aws_iam_instance_profile" "observability" {
  name = "project2-observability-profile"
  role = aws_iam_role.observability.name
}

# Internet Gateway
resource "aws_internet_gateway" "observability" {
  vpc_id = var.vpc_id

  tags = {
    Name = "project2-observability-igw"
  }
}

# Route Table
resource "aws_route_table" "observability" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.observability.id
  }

  tags = {
    Name = "project2-observability-rt"
  }
}

# Associate Route Table with Subnet
resource "aws_route_table_association" "observability" {
  subnet_id      = var.subnet_id
  route_table_id = aws_route_table.observability.id
}

# Security Group
resource "aws_security_group" "observability" {
  name        = "project2-observability-sg"
  description = "Security group for observability project"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "observability" {
  ami                  = "ami-0c02fb55956c7d316"
  instance_type        = var.instance_type
  key_name             = var.key_name
  subnet_id            = var.subnet_id
  iam_instance_profile = aws_iam_instance_profile.observability.name

  vpc_security_group_ids = [aws_security_group.observability.id]

  tags = {
    Name = "project2-observability"
  }
}
