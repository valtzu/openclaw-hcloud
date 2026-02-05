terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.5.3"
    }
    hcloud = {
      source = "hetznercloud/hcloud"
      version = "1.60.0"
    }
  }
}

provider "hcloud" {
  token = var.HCLOUD_TOKEN
}

resource "hcloud_server" "openclaw" {
  image = "docker-ce"
  name = "openclaw"
  server_type = "cx33"
  location = "hel1"
  ssh_keys = [for o in hcloud_ssh_key.ssh_keys : o.name]
  user_data = templatefile("cloud-config.yml.tftpl", {
  })
  firewall_ids = [hcloud_firewall.openclaw.id]
  public_net {
    ipv4_enabled = true
    ipv6_enabled = false
  }
}

data "http" "myip" {
  url = "https://ifconfig.co"
}

resource "hcloud_firewall" "openclaw" {
  name = "openclaw"
  rule {
    direction = "in"
    protocol = "tcp"
    description = "Admin"
    source_ips = [chomp(data.http.myip.response_body)]
    # source_ips = ["1.1.1.1"]
  }
}

resource "local_sensitive_file" "ssh_config" {
  filename = "../ssh_config"
  content = templatefile("${path.module}/ssh_config.tftpl", {
    ip = hcloud_server.openclaw.ipv4_address,
  })
}

resource "local_sensitive_file" "openclaw_dotenv" {
  filename = "../app/.env"
  content = templatefile("${path.module}/.env.tftpl", {
    OPENCLAW_GATEWAY_TOKEN = random_password.OPENCLAW_GATEWAY_TOKEN.result,
    OPENAI_API_KEY = var.OPENAI_API_KEY,
  })
}

resource "random_password" "OPENCLAW_GATEWAY_TOKEN" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "hcloud_ssh_key" "ssh_keys" {
  for_each = var.SSH_PUBLIC_KEYS
  name = each.key
  public_key = file(each.value)
}
