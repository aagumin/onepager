variable "server_name" {
  description = "Timeweb Cloud server name."
  type        = string
  default     = "onepager"
}

variable "hostname" {
  description = "Server hostname."
  type        = string
  default     = "onepager"
}

variable "location" {
  description = "Timeweb Cloud location, for example ru-1."
  type        = string
  default     = "ru-1"
}

variable "availability_zone" {
  description = "Timeweb Cloud availability zone for the server and floating IPv4."
  type        = string
  default     = "msk-1"
}

variable "ssh_public_key_path" {
  description = "Path to your public SSH key."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "domain_name" {
  description = "Optional domain name. Leave empty when testing by IP."
  type        = string
  default     = ""
}

variable "certbot_email" {
  description = "Email for Let's Encrypt registration. Leave empty to use --register-unsafely-without-email."
  type        = string
  default     = ""
}

variable "cpu" {
  description = "CPU cores."
  type        = number
  default     = 1
}

variable "ram_mb" {
  description = "RAM in MB."
  type        = number
  default     = 1024
}

variable "disk_mb" {
  description = "Disk size in MB."
  type        = number
  default     = 15360

  validation {
    condition     = var.disk_mb >= 15360 && var.disk_mb <= 2048000 && var.disk_mb % 5120 == 0
    error_message = "Timeweb disk size must be between 15360 and 2048000 MB inclusive, with step 5120 MB."
  }
}
