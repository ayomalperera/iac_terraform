resource "aws_lb" "nginx" {


  name = "nginx-alb"


  load_balancer_type = "application"


  security_groups = [
    aws_security_group.alb.id
  ]


  subnets = [

    aws_subnet.public1.id,
    aws_subnet.public2.id

  ]


}


resource "aws_lb_target_group" "nginx" {


  name = "nginx-target-ip"


  port = 80

  protocol = "HTTP"


  vpc_id = aws_vpc.main.id

  target_type = "ip"

  health_check {

    path = "/"

    matcher = "200"

  }


}


resource "aws_lb_listener" "http" {


  load_balancer_arn = aws_lb.nginx.arn


  port = 80

  protocol = "HTTP"


  default_action {

    type = "forward"


    target_group_arn = aws_lb_target_group.nginx.arn

  }

}
