resource "aws_ecs_service" "nginx" {


  name = "nginx-service"


  cluster = aws_ecs_cluster.nginx.id


  task_definition = aws_ecs_task_definition.nginx.arn


  desired_count = 2


  launch_type = "FARGATE"



  network_configuration {


    subnets = [

      aws_subnet.public1.id,
      aws_subnet.public2.id

    ]


    security_groups = [

      aws_security_group.ecs.id

    ]


    assign_public_ip = true

  }



  load_balancer {


    target_group_arn = aws_lb_target_group.nginx.arn


    container_name = "nginx"


    container_port = 80


  }



  depends_on = [

    aws_lb_listener.http

  ]


}
