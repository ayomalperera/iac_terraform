resource "aws_ecs_task_definition" "nginx" {


  family = "nginx"


  network_mode = "awsvpc"


  requires_compatibilities = [
    "FARGATE"
  ]


  cpu = "256"

  memory = "512"



  execution_role_arn = aws_iam_role.ecs_execution_role.arn



  container_definitions = jsonencode([

    {

      name = "nginx"


      image = "${aws_ecr_repository.nginx.repository_url}:latest"


      essential = true



      portMappings = [

        {

          containerPort = 80

          hostPort = 80

        }

      ]

    }

  ])


}

# CloudWatch logs

resource "aws_cloudwatch_log_group" "ecs" {

  name = "/ecs/nginx"

  retention_in_days = 7
}
