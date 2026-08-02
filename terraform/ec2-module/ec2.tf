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

data "terraform_remote_state" "security" {
  backend = "local"

  config = {
    path = "../security-module/terraform.tfstate"
  }
}

data "terraform_remote_state" "vpc" {
  backend = "local"

  config = {
    path = "../vpc-module/terraform.tfstate"
  }
}

resource "aws_instance" "main" {

  for_each                    = data.terraform_remote_state.vpc.outputs.public-id
  ami                         = "ami-004f790b835b26145"
  instance_type               = "t3.micro"
  key_name                    = "user"
  subnet_id                   = data.terraform_remote_state.vpc.outputs.public-id[each.key]
  security_groups             = [data.terraform_remote_state.security.outputs.my-sg-id]
  associate_public_ip_address = true

  user_data = <<-EOF
             #!/bin/bash
             sudo dnf update -y
             sudo dnf install docker -y
             sudo systemctl enable docker
             sudo systemctl start docker
             sudo docker pull parth3570/django-todo-demo:v5
             sudo docker run -d --name django-server -p 80:8000 --restart unless-stopped parth3570/django-todo-demo:lastest
             EOF

  tags = {
    Name = "my-server-${each.key}"
  }
}

output "instance-id" {
  value = {
    for key, instance in aws_instance.main:
    key => instance.id
  }
}
