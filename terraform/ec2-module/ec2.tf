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

data "aws_vpc" "vpc" {
  tags = {
    Name = "my-vpc"
  }
}

data "aws_subnets" "subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.vpc.id]
  }
}

data "aws_security_group" "sg" {
  tags = {
    Name = "my-sg"
  }
}

resource "aws_instance" "main" {

  count = 2

  ami                         = "ami-004f790b835b26145"
  instance_type               = "t3.micro"
  key_name                    = "user"
  subnet_id                   = data.aws_subnets.subnets.ids[count.index]
  security_groups             = [data.aws_security_group.sg.id]
  associate_public_ip_address = true

  user_data = <<-EOF
             #!/bin/bash
             sudo dnf update -y
             sudo dnf install docker -y
             sudo systemctl enable docker
             sudo systemctl start docker
             sudo docker pull parth3570/django-todo-demo:v5
             sudo docker run -d -e DB_HOST=mysql-db.c4toskiaohpp.us-east-1.rds.amazonaws.com --name django-server -p 80:8000 --restart unless-stopped parth3570/django-todo-demo:lastest
             EOF

  tags = {
    Name = "my-server-${count.index}",
    EVN  = "my-server"
  }
}

output "instance-id" {
  value = {
    for key, instance in aws_instance.main :
    key => instance.id
  }
}
