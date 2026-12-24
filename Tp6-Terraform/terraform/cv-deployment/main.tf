terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  alias = "web1"
  host  = "ssh://vagrant@192.168.56.11:22"
}

provider "docker" {
  alias = "web2"
  host  = "ssh://vagrant@192.168.56.12:22"
}

resource "docker_image" "cv_web1" {
  provider = docker.web1
  name     = var.cv_image
}

resource "docker_image" "cv_web2" {
  provider = docker.web2
  name     = var.cv_image
}

resource "docker_container" "cv_web1" {
  provider = docker.web1
  name     = "cv-one-page-web1"
  image    = docker_image.cv_web1.image_id

  ports {
    internal = 80
    external = 8001
  }
}

resource "docker_container" "cv_web2" {
  provider = docker.web2
  name     = "cv-one-page-web2"
  image    = docker_image.cv_web2.image_id

  ports {
    internal = 80
    external = 8002
  }
}
resource "docker_image" "nginx_proxy" {
  provider = docker.web1
  name     = "sen5e1/cv-reverse-proxy:1.0"
}

resource "docker_container" "nginx_proxy" {
  provider = docker.web1

  name  = "nginx-reverse-proxy"
  image = docker_image.nginx_proxy.image_id

  restart = "unless-stopped"

  ports {
    internal = 80
    external = 8088
  }

  depends_on = [
    docker_container.cv_web1,
    docker_container.cv_web2
  ]
}
