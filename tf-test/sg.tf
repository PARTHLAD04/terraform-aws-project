
resource "aws_security_group" "my-sg" {
  vpc_id = aws_vpc.my-vpc.id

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
  vpc_id = aws_vpc.my-vpc.id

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

# 3. Create a Security Group to control traffic to the database
resource "aws_security_group" "rds-sg" {
  name        = "rds-security-group"
  description = "Allow inbound database traffic"
  vpc_id      = aws_vpc.my-vpc.id

  # Inbound rule: Allow PostgreSQL traffic (Port 5432) from a web/app security group
  ingress {
    description     = "Allow traffic from application tier"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    cidr_blocks = [ "0.0.0.0/0"]
    security_groups = [aws_security_group.my-sg.id] # Replace with your App/Web EC2 Security Group ID
  }

  # Outbound rule: Allow all traffic out
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}




