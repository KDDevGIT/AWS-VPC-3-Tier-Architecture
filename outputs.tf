output "vpc_id" {
value = aws_vpc.this.id
}


output "public_subnet_ids" {
    value = [for s in aws_subnet.public : s.id]
}

output "app_subnet_ids" {
    value = [for s in aws_subnet.app : s.id]
}

output "db_subnet_ids" {
    value = [for s in aws_subnet.db : s.id]
}

output "web_sg_id" {
    value = aws_security_group.web_sg.id 
}

output "app_sg_id" {
  value = aws_security_group.app_sg.id 
}

output "db_sg_id" {
  value = aws_security_group.db_sg.id 
}

