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
    # hetznerdns = {
    #   source = "timohirt/hetznerdns"
    #   version = "1.1.1"
    # }
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.6.2"
    }
  }
}
