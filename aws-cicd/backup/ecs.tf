############################
# ECS Cluster
############################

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


############################
# CloudWatch Logs
############################

resource "aws_cloudwatch_log_group" "nginx" {

  name = "/ecs/nginx"

  retention_in_days = 30

}


############################
# ECS Task Definition
############################

resource "aws_ecs_task_definition" "nginx" {


  family = "nginx"


  cpu = 512

  memory = 1024


  network_mode = "awsvpc"


  requires_compatibilities = [
    "FARGATE"
  ]


  execution_role_arn =
    aws_iam_role.ecs_execution_role.arn



  container_definitions = jsonencode([

    {

      name = "nginx"


      image = "${aws_ecr_repository.nginx.repository_url}:${var.image_tag}"


      essential = true



      portMappings = [

        {

          containerPort = 80

          protocol = "tcp"

        }

      ]



      logConfiguration = {


        logDriver = "awslogs"


        options = {


          awslogs-group =
            aws_cloudwatch_log_group.nginx.name


          awslogs-region =
            var.aws_region


          awslogs-stream-prefix =
            "nginx"


        }

      }


      healthCheck = {


        command = [
          "CMD-SHELL",
          "curl -f http://localhost/ || exit 1"
        ]


        interval = 30

        timeout = 5

        retries = 3

      }


    }

  ])

}



############################
# ECS Service
############################


resource "aws_ecs_service" "nginx" {


  name = "nginx-service"


  cluster =
    aws_ecs_cluster.nginx.id



  task_definition =
    aws_ecs_task_definition.nginx.arn



  desired_count = 2



  launch_type = "FARGATE"



  deployment_minimum_healthy_percent = 100


  deployment_maximum_percent = 200



  deployment_circuit_breaker {


    enable = true


    rollback = true

  }



  health_check_grace_period_seconds = 60



  load_balancer {


    target_group_arn =
      aws_lb_target_group.nginx.arn


    container_name = "nginx"


    container_port = 80

  }



  network_configuration {


    subnets = [

      aws_subnet.private1.id,

      aws_subnet.private2.id

    ]



    security_groups = [

      aws_security_group.ecs.id

    ]



    assign_public_ip = false

  }



  depends_on = [

    aws_lb_listener.https

  ]


  lifecycle {


    ignore_changes = [

      task_definition

    ]

  }


}



############################
# ECS Auto Scaling
############################


resource "aws_appautoscaling_target" "ecs" {


  max_capacity = 6


  min_capacity = 2



  resource_id =
    "service/${aws_ecs_cluster.nginx.name}/${aws_ecs_service.nginx.name}"



  scalable_dimension =
    "ecs:service:DesiredCount"



  service_namespace =
    "ecs"


}



resource "aws_appautoscaling_policy" "cpu" {


  name = "nginx-cpu-scaling"



  policy_type = "TargetTrackingScaling"



  resource_id =
    aws_appautoscaling_target.ecs.resource_id



  scalable_dimension =
    aws_appautoscaling_target.ecs.scalable_dimension



  service_namespace =
    aws_appautoscaling_target.ecs.service_namespace



  target_tracking_scaling_policy_configuration {


    target_value = 70



    predefined_metric_specification {


      predefined_metric_type =
        "ECSServiceAverageCPUUtilization"

    }


    scale_in_cooldown = 300


    scale_out_cooldown = 60


  }


}
