resource "aws_instance" "main" {

  depends_on = [ aws_db_instance.postgres]
  for_each                    = var.subnets_map
  ami                         = "ami-004f790b835b26145"
  instance_type               = "t3.micro"
  key_name                    = "user"
  subnet_id                   = aws_subnet.public[each.key].id
  security_groups             = [aws_security_group.my-sg.id]
  associate_public_ip_address = true

  user_data = <<-EOF
             #!/bin/bash
             dnf update -y
             dnf install docker -y
             systemctl enable docker
             systemctl start docker
             docker pull parth3570/django-todo-demo:v2
             docker run -d --name django-server -p 80:8000 --restart unless-stopped parth3570/django-todo-demo:v2
             EOF

  tags = {
    Name = "my-server-${each.key}"
  }
}


