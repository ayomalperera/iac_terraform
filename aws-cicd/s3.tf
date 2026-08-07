resource "aws_s3_bucket" "pipeline_artifacts" {


  bucket = "nginx-codepipeline-artifacts-${var.account_id}"


  force_destroy = true


}
#Enable encryption:
resource "aws_s3_bucket_server_side_encryption_configuration" "pipeline_encrypt" {


  bucket = aws_s3_bucket.pipeline_artifacts.id


  rule {


    apply_server_side_encryption_by_default {


      sse_algorithm = "AES256"

    }

  }

}
