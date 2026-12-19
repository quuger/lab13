packer {
  required_plugins {
    yandex = {
      source  = "github.com/hashicorp/yandex"
      version = ">= 1.1.2"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1.1.0"
    }
  }
}

source "yandex" "web" {
  folder_id           = var.folder
  subnet_id           = var.subnet
  zone                = "ru-central1-a"
  source_image_family = "ubuntu-2204-lts"
  image_name          = "hw13-web-${formatdate("YYYYMMDDhhmmss", timestamp())}"
  ssh_port            = 443
  ssh_timeout         = "2m"
  metadata = {
    user-data = <<-DATA
      #cloud-config
      runcmd:
        - echo 'Port 443' > /etc/ssh/sshd_config.d/hw13.conf
        - systemctl restart ssh
    DATA
  }
  ssh_username = "ubuntu"
  use_ipv4_nat = true
  disk_size_gb = 10
}

variable "folder" {
  type = string
}
variable "subnet" {
  type = string
}

build {
  sources = ["source.yandex.web"]
  provisioner "ansible" {
    playbook_file = "prepare.yml"
    user          = "ubuntu"
  }
  post-processor "manifest" {
    output     = "manifest.json"
    strip_path = true
  }
}
