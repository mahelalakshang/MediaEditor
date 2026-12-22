variable "region" {
  type    = string
  default = "ap-southeast-2"
}

variable "project" {
  type    = string
  default = "media-pipeline"
}

variable "instance_type" {
  type    = string
  default = "t3.large"
}

variable "volume_size_gb" {
  type    = number
  default = 30
}

variable "allowed_cidrs" {
  description = "Who may reach the app on ports 80/443. Use [\"<your-ip>/32\"] to lock it to yourself."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "cpu_credits" {
  description = "standard = throttle when credits run out (no surprise bill); unlimited = burst and pay"
  type        = string
  default     = "standard"
}
