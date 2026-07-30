resource "aws_db_subnet_group" "db_subnets" {
  name       = "main-db-subnet-group"
  subnet_ids = [for subnet in aws_subnet.public : subnet.id] 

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
  vpc_security_group_ids = [aws_security_group.rds-sg.id]
  
  publicly_accessible  = true
}

output "output" {
  value = aws_db_instance.database.endpoint
}