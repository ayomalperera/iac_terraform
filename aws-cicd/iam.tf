########################################
# CodeBuild IAM Role
########################################

resource "aws_iam_role" "codebuild_role" {

  name = "codebuild-ecr-role"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "codebuild.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]

  })
}


########################################
# CodeBuild Permissions
########################################

resource "aws_iam_role_policy" "codebuild_policy" {

  name = "codebuild-policy"

  role = aws_iam_role.codebuild_role.id


  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {
        Sid = "CloudWatchLogs"

        Effect = "Allow"

        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = "*"
      },


      {
        Sid = "PipelineArtifactAccess"

        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]

        Resource = [
          aws_s3_bucket.pipeline_artifacts.arn,
          "${aws_s3_bucket.pipeline_artifacts.arn}/*"
        ]
      },


      {
        Sid = "ECRLogin"

        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },


      {
        Sid = "ECRPush"

        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:CompleteLayerUpload",
          "ecr:GetDownloadUrlForLayer",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart"
        ]

        Resource = aws_ecr_repository.nginx.arn
      }

    ]

  })
}



########################################
# CodePipeline IAM Role
########################################

resource "aws_iam_role" "pipeline_role" {

  name = "codepipeline-role"


  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {
        Effect = "Allow"

        Principal = {
          Service = "codepipeline.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }

    ]

  })

}



########################################
# CodePipeline Permissions
########################################

resource "aws_iam_role_policy" "pipeline_policy" {

  name = "codepipeline-policy"


  role = aws_iam_role.pipeline_role.id


  policy = jsonencode({

    Version = "2012-10-17"


    Statement = [


      ####################################
      # S3 Artifact Bucket
      ####################################

      {

        Sid = "S3ArtifactAccess"

        Effect = "Allow"

        Action = [

          "s3:GetObject",

          "s3:GetObjectVersion",

          "s3:PutObject",

          "s3:GetBucketVersioning",

          "s3:GetBucketLocation",

          "s3:ListBucket"

        ]

        Resource = [

          aws_s3_bucket.pipeline_artifacts.arn,

          "${aws_s3_bucket.pipeline_artifacts.arn}/*"

        ]

      },



      ####################################
      # CodeBuild
      ####################################

      {

        Sid = "CodeBuildAccess"

        Effect = "Allow"

        Action = [

          "codebuild:StartBuild",

          "codebuild:BatchGetBuilds"

        ]

        Resource = aws_codebuild_project.nginx_build.arn

      },



      ####################################
      # GitHub Connection
      ####################################

      {

        Sid = "GitHubConnection"

        Effect = "Allow"

        Action = [

          "codestar-connections:UseConnection"

        ]

        Resource = aws_codestarconnections_connection.github.arn

      },



      ####################################
      # ECS Deployment
      ####################################

      {

        Sid = "ECSDeployment"

        Effect = "Allow"

        Action = [

          "ecs:DescribeServices",

          "ecs:DescribeTaskDefinition",

          "ecs:RegisterTaskDefinition",

          "ecs:UpdateService"

        ]

        Resource = "*"

      },



      ####################################
      # Pass ECS Execution Role
      ####################################

      {

        Sid = "PassECSTaskRole"

        Effect = "Allow"

        Action = [

          "iam:PassRole"

        ]

        Resource = [

          aws_iam_role.ecs_execution_role.arn

        ]


        Condition = {

          StringEquals = {

            "iam:PassedToService" = "ecs-tasks.amazonaws.com"

          }

        }

      }


    ]

  })

}




########################################
# ECS Task Execution Role
########################################

resource "aws_iam_role" "ecs_execution_role" {


  name = "ecs-task-execution-role"


  assume_role_policy = jsonencode({

    Version = "2012-10-17"


    Statement = [

      {

        Effect = "Allow"


        Principal = {

          Service = "ecs-tasks.amazonaws.com"

        }


        Action = "sts:AssumeRole"

      }

    ]

  })

}




########################################
# ECS Managed Policy Attachment
########################################

resource "aws_iam_role_policy_attachment" "ecs_execution" {


  role = aws_iam_role.ecs_execution_role.name


  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"

}
