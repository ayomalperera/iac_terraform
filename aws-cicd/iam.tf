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



#CodeBuild Permissions
resource "aws_iam_role_policy" "codebuild_policy" {

  role = aws_iam_role.codebuild_role.id


  policy = jsonencode({

    Version = "2012-10-17"


    Statement = [


      {
        Effect = "Allow"

        Action = [
          "logs:*"
        ]

        Resource = "*"
      },


      {
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },


      {
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart"
        ]

        Resource = aws_ecr_repository.nginx.arn

      }


    ]

  })

}

#CodePipeline Role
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
#CodePipeline Permissions
resource "aws_iam_role_policy" "pipeline_policy" {


  role = aws_iam_role.pipeline_role.id


  policy = jsonencode({

    Version = "2012-10-17"


    Statement = [

      {
        Effect = "Allow"

        Action = [
          "s3:*",
          "codebuild:*",
          "codestar-connections:*"
        ]

        Resource = "*"

      }

    ]

  })

}
