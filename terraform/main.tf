terraform {
  required_version = ">= 1.0"
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.23.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

resource "kubernetes_namespace" "devops" {
  metadata {
    name = "devops-terraform"
    labels = {
      managed-by = "terraform"
      project    = "devops-portfolio"
    }
  }
}

resource "kubernetes_deployment" "portfolio" {
  metadata {
    name      = "portfolio-terraform"
    namespace = kubernetes_namespace.devops.metadata[0].name
    labels = {
      app = "portfolio-terraform"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "portfolio-terraform"
      }
    }

    template {
      metadata {
        labels = {
          app = "portfolio-terraform"
        }
      }

      spec {
        container {
          image = "devops-app:v1"
          name  = "portfolio-app"
          port {
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "portfolio" {
  metadata {
    name      = "portfolio-service-terraform"
    namespace = kubernetes_namespace.devops.metadata[0].name
  }

  spec {
    selector = {
      app = kubernetes_deployment.portfolio.spec[0].template[0].metadata[0].labels.app
    }

    port {
      port        = 80
      target_port = 80
      node_port   = 30081
    }

    type = "NodePort"
  }
}
