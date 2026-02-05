variable "HCLOUD_TOKEN" {
  type = string
}

variable "SSH_PUBLIC_KEYS" {
  type = map(string)
  default = {
    admin = "~/.ssh/id_rsa.pub"
  }
}

variable "OPENAI_API_KEY" {
  type = string
}
