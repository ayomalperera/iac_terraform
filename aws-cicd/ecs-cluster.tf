resource "aws_ecs_cluster" "nginx" {

  name = "nginx-cluster"


  setting {

    name  = "containerInsights"
    value = "enabled"

  }


  tags = {

    Environment = "prod"

    Application = "nginx"

  }

}
