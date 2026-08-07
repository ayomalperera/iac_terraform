variable "aws_region" {
  default = "ap-southeast-1"
}


variable "account_id" {
  default = "590183741069"
}


variable "repository_name" {
  default = "ayomalperera/nginx-docker"
}


variable "github_owner" {
  default = "ayomalperera"
}


variable "github_repo" {
  default = "nginx-docker"
}


variable "github_branch" {
  default = "main"
}




variable "image_tag" {

  description = "Docker image version"

  default = "latest"

}
