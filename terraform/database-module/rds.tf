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

data "terraform_remote_state" "security" {
  backend = "local"

  config = {
    path = "../security-module/terraform.tfstate"
  }
}

resource "aws_db_subnet_group" "db_subnets" {
  name       = "main-db-subnet-group"
  subnet_ids = [for subnet in data.terraform_remote_state.vpc.outputs.public-subnet-id : subnet] 

  tags = {
    Name = "My DB Subnet Group"
  }
}

resource "aws_db_instance" "database" {
  identifier           = "mysql-db"
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.4.9"
  instance_class       = "db.t3.micro"
  db_name              = "myappdb"
  username             = "admin"
  password             = "adminqwerty" # Securely handle via variables or Secrets Manager in production

  db_subnet_group_name   = aws_db_subnet_group.db_subnets.name
  vpc_security_group_ids = [data.terraform_remote_state.security.outputs.rds-sg-id]
  
  publicly_accessible  = true
  skip_final_snapshot = true
  final_snapshot_identifier = true
  
}

output "output" {
  value = aws_db_instance.database.endpoint
}