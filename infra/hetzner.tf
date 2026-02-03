provider "hcloud" {
  token = var.HCLOUD_TOKEN
}

# provider "docker" {
#   host     = "ssh://root@${hcloud_server.openclaw.ipv4_address}:22"
#   ssh_opts = ["-o", "StrictHostKeyChecking=no", "-o", "UserKnownHostsFile=/dev/null", "-o", "ConnectTimeout=120"]
#   # disable_docker_daemon_check = true
# }
#
# resource "docker_image" "openclaw" {
#   name = "alpine/openclaw"
# }
#
# # Create a container
# resource "docker_container" "openclaw" {
#   image = docker_image.openclaw.image_id
#   name  = "openclaw"
#   env = [
#     "OPENCLAW_GATEWAY_TOKEN=${var.OPENCLAW_GATEWAY_TOKEN}",
#     "OPENCLAW_GATEWAY_MODE=local",
#     "OPENCLAW_GATEWAY_BIND=lan",
#     "OPENCLAW_GATEWAY_PORT=18789",
#     "OPENCLAW_CONFIG_DIR=/root/.openclaw",
#     "OPENCLAW_WORKSPACE_DIR=/root/.openclaw/workspace",
#     "GOG_KEYRING_PASSWORD=change-me-now",
#     "XDG_CONFIG_HOME=/home/node/.openclaw",
#   ]
#   command = [
#     "node",
#     "dist/index.js",
#     "gateway",
#     "--port", "18789",
#   ]
#   ports {
#     internal = 18789
#     external = 18789
#     ip = "127.0.0.1"
#   }
# }

# provider "hetznerdns" {
#   apitoken = var.HCLOUD_DNS_TOKEN
# }

# data "hcloud_floating_ip" "openclaw" {
#   with_selector = "name=openclaw" # create this in admin panel and tag with name=openclaw
# }

resource "hcloud_server" "openclaw" {
  image = "docker-ce"
  name = "openclaw"
  server_type = "cx33"
  location = "hel1"
  ssh_keys = [for o in hcloud_ssh_key.ssh_keys : o.name]
  # user_data = templatefile("cloud-config.yml.tpl", {
  #   floating_ip = data.hcloud_floating_ip.openclaw.ip_address,
  # })
  firewall_ids = [hcloud_firewall.openclaw.id]
  public_net {
    ipv4_enabled = true
    ipv6_enabled = false
  }
}

# resource "hcloud_floating_ip_assignment" "main" {
#   floating_ip_id = data.hcloud_floating_ip.openclaw.id
#   server_id      = hcloud_server.openclaw.id
# }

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

# resource "hcloud_load_balancer" "lb" {
#   name = "lb"
#   load_balancer_type = "lb11"
#   location = "hel1"
#   algorithm { type =  "round_robin" }
# }
#
# resource hcloud_managed_certificate "lb" {
#   name = "lb"
#   domain_names = [var.DOMAIN]
# }
#
# resource "hcloud_load_balancer_service" "load_balancer_service" {
#   load_balancer_id = hcloud_load_balancer.lb.id
#   protocol = "https"
#   listen_port = 443
#   destination_port = 18789
#   http {
#     certificates = [hcloud_managed_certificate.lb.id]
#     redirect_http = false
#   }
#   # proxyprotocol = true
# }

# resource "hcloud_load_balancer_target" "lb-target" {
#   load_balancer_id = hcloud_load_balancer.lb.id
#   type = "server"
#   server_id = hcloud_server.openclaw.id
#   use_private_ip = true
# }

# resource "hcloud_floating_ip" "ipv4" {
#   name  = "ipv4"
#   type = "ipv4"
#   delete_protection = true
#   lifecycle {
#     prevent_destroy = true
#   }
#   server_id = hcloud_server.openclaw.id
#   home_location = "hel1"
# }

resource "hcloud_ssh_key" "ssh_keys" {
  for_each = var.SSH_PUBLIC_KEYS
  name = each.key
  public_key = file(each.value)
}

# resource "hetznerdns_zone" "zone" {
#   name = var.DOMAIN
#   ttl = 30
# }

# resource "hetznerdns_record" "proxy_a" {
#   zone_id = hetznerdns_zone.zone.id
#   name = "proxy"
#   value = hcloud_load_balancer.lb.ipv4
#   type = "A"
# }
