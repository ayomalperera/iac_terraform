output "alb_dns" {

  value = aws_lb.nginx.dns_name

}
