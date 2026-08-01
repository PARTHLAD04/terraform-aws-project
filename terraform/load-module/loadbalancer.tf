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

data "terraform_remote_state" "instance" {
  backend = "local"

  config = {
    path = "../ec2-module/terraform.tfstate"
  }
}

data "terraform_remote_state" "vpc" {
  backend = "local"

  config = {
    path = "../vpc-module/terraform.tfstate"
  }
}

resource "aws_lb" "my-alb" {
  name               = "example-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [data.terraform_remote_state.security.outputs.alb-sg-id]
  subnets            = data.terraform_remote_state.vpc.outputs.public-subnet-id

  enable_deletion_protection = false

  tags = {
    Environment = "production"
  }
}

# 3. Target Group for routing traffic
resource "aws_lb_target_group" "my-tg" {
  name        = "example-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }
}

# 4. HTTP Listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.my-alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.my-tg.arn
  }
}


resource "aws_lb_target_group_attachment" "tg_attachment" {

  for_each         = data.terraform_remote_state.instance.outputs.instance-id
  target_group_arn = aws_lb_target_group.my-tg.arn
  target_id        = data.terraform_remote_state.instance.outputs.instance-id[each.key]
  port             = 80
}
