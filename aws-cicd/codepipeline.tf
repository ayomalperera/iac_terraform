resource "aws_codepipeline" "nginx_pipeline" {

  name = "nginx-ecr-pipeline"

  role_arn = aws_iam_role.pipeline_role.arn


  artifact_store {

    type = "S3"

    location = aws_s3_bucket.pipeline_artifacts.bucket

  }


  stage {

    name = "Source"

    action {

      name = "GitHub_Source"

      category = "Source"

      owner = "AWS"

      provider = "CodeStarSourceConnection"

      version = "1"

      output_artifacts = [
        "source_output"
      ]

      configuration = {

        ConnectionArn = aws_codestarconnections_connection.github.arn

        FullRepositoryId = "${var.github_owner}/${var.github_repo}"

        BranchName = var.github_branch

      }

    }

  }



  stage {

    name = "Build"

    action {

      name = "Docker_Build"

      category = "Build"

      owner = "AWS"

      provider = "CodeBuild"

      version = "1"


      input_artifacts = [
        "source_output"
      ]


      output_artifacts = [
        "build_output"
      ]


      configuration = {

        ProjectName = aws_codebuild_project.nginx_build.name

      }

    }

  }



  stage {

    name = "Deploy"


    action {

      name = "Deploy_to_ECS"


      category = "Deploy"


      owner = "AWS"


      provider = "ECS"


      version = "1"


      input_artifacts = [
        "build_output"
      ]


      configuration = {


        ClusterName = aws_ecs_cluster.nginx.name


        ServiceName = aws_ecs_service.nginx.name


        FileName = "imagedefinitions.json"


      }

    }

  }

}
