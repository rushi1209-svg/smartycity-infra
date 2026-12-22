variable "namespace" {
  type    = string
  default = "argocd"
}

variable "argocd_chart_version" {
  description = "argo/argo-cd chart version. Pin; bump deliberately."
  type        = string
  default     = "7.7.11"
}

variable "argocd_apps_chart_version" {
  description = "argo/argocd-apps chart version."
  type        = string
  default     = "2.0.2"
}

variable "domain" {
  type    = string
  default = "argocd.local"
}

variable "server_insecure" {
  description = "Serve plain HTTP inside the cluster (TLS terminates at the gateway)."
  type        = bool
  default     = true
}

variable "root_app_name" {
  type    = string
  default = "root"
}

variable "gitops_repo_url" {
  description = "Repo holding the app-of-apps manifests."
  type        = string
}

variable "gitops_path" {
  type = string
}

variable "gitops_target_revision" {
  type    = string
  default = "main"
}
