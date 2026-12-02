variable "app_image" {
  description = "Docker image for the app, built by the GitHub Actions workflow"
  type        = string
  default     = "cicd-app:latest"
}

variable "app_port" {
  description = "Host port where the app is exposed"
  type        = number
  default     = 8080
}
