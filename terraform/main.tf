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

# Permisos CloudWatch para EC2
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  role       = aws_iam_role.observability.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}

# Permisos SSM para EC2
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.observability.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance Profile
resource "aws_iam_instance_profile" "observability" {
  name = "project2-observability-profile"
  role = aws_iam_role.observability.name
}

# IAM Role para Lambda
resource "aws_iam_role" "lambda" {
  name = "project2-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# Permisos para Lambda
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_ssm" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMFullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda_ec2" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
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

# Lambda Function
resource "aws_lambda_function" "auto_remediation" {
  filename         = "../lambda/auto_remediation.zip"
  function_name    = "project2-auto-remediation"
  role             = aws_iam_role.lambda.arn
  handler          = "auto_remediation.lambda_handler"
  runtime          = "python3.9"

  tags = {
    Name = "project2-auto-remediation"
  }
}

# SNS trigger for Lambda
resource "aws_sns_topic_subscription" "lambda" {
  topic_arn = "arn:aws:sns:us-east-1:101551113442:project2-alerts"
  protocol  = "lambda"
  endpoint  = aws_lambda_function.auto_remediation.arn
}

# Permission for SNS to invoke Lambda
resource "aws_lambda_permission" "sns" {
  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.auto_remediation.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = "arn:aws:sns:us-east-1:101551113442:project2-alerts"
}