resource "aws_codebuild_project" "nginx_build" {


  name = "nginx-docker-build"


  service_role = aws_iam_role.codebuild_role.arn



  artifacts {

    type = "CODEPIPELINE"

  }



  source {

    type = "CODEPIPELINE"

    buildspec = "buildspec.yml"

  }



  environment {


    compute_type = "BUILD_GENERAL1_SMALL"


    image = "aws/codebuild/amazonlinux-x86_64-standard:5.0"


    type = "LINUX_CONTAINER"


    privileged_mode = true

  }


}
