output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "eb_security_group_id" {
  value = aws_security_group.eb.id
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}
