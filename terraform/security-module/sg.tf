terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.56.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "terraform_remote_state" "vpc" {
  backend = "local"

  config = {
    path = "../vpc-module/terraform.tfstate"
  }
}

resource "aws_security_group" "my-sg" {
  name   = "my-security-group"
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my-sg"
  }
}

resource "aws_security_group" "alb-sg" {
  name   = "alb-security-group"
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_id
  ingress {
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

  tags = {
    Name = "alb-sg"
  }
}


resource "aws_security_group" "rds-sg" {
  name        = "rds-security-group"
  description = "Allow inbound database traffic"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  # Inbound rule: Allow PostgreSQL traffic (Port 5432) from a web/app security group
  ingress {
    description     = "Allow traffic from application tier"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    cidr_blocks     = ["0.0.0.0/0"]
    security_groups = [aws_security_group.my-sg.id] # Replace with your App/Web EC2 Security Group ID
  }

  # Outbound rule: Allow all traffic out
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-sg"
  }
}

output "rds-sg-id" {
  value = aws_security_group.rds-sg.id
}
output "alb-sg-id" {
  value = aws_security_group.alb-sg.id
}
output "my-sg-id" {
  value = aws_security_group.my-sg.id
}




