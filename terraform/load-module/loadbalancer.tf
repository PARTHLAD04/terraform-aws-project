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

data "aws_security_group" "sg" {
  tags = {
    Name = "alb-sg"
  }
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

data "aws_instances" "instances" {
  filter {
    name   = "tag:EVN"
    values = ["my-server"]
  }
}

output "name" {
  value = data.aws_instances.instances.ids
}

resource "aws_lb" "my-alb" {
  name               = "example-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [data.aws_security_group.sg.id]
  subnets            = data.aws_subnets.subnets.ids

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
  vpc_id      = data.aws_vpc.vpc.id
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

 count = length(data.aws_instances.instances.ids)
  target_group_arn = aws_lb_target_group.my-tg.arn
  target_id        = data.aws_instances.instances.ids[count.index]
  port             = 80
}
