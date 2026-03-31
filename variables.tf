# ประกาศตัวแปร Project ID
variable "project_id" {
  type = string
}

# ประกาศตัวแปร Region (ต้องมีตัวนี้!)
variable "region" {
  type    = string
  default = "asia-southeast1"
}

# ประกาศตัวแปร Zone (ต้องมีตัวนี้!)
variable "zone" {
  type    = string
  default = "asia-southeast1-b"
}

# ประกาศตัวแปร Password
variable "db_password" {
  type      = string
  sensitive = true
}

# ประกาศตัวแปร GitHub Repo
variable "git_repo" {
  type = string
}