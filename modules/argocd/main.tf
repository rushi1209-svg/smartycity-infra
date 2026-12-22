# The hand-off point. Terraform installs Argo CD and ONE root Application that points
# at the GitOps repo. Everything inside the cluster after that is owned by Argo CD.
resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = var.namespace
  create_namespace = true
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  atomic           = true
  timeout          = 600

  values = [yamlencode({
    global = { domain = var.domain }
    configs = {
      params = { "server.insecure" = var.server_insecure }
    }
  })]
}

resource "helm_release" "root_app" {
  name       = "argocd-root-app"
  namespace  = var.namespace
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = var.argocd_apps_chart_version
  atomic     = true

  values = [yamlencode({
    applications = {
      (var.root_app_name) = {
        namespace = var.namespace
        project   = "default"
        source = {
          repoURL        = var.gitops_repo_url
          targetRevision = var.gitops_target_revision
          path           = var.gitops_path
          directory      = { recurse = false }
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = var.namespace
        }
        syncPolicy = {
          automated   = { prune = true, selfHeal = true }
          syncOptions = ["CreateNamespace=true"]
        }
      }
    }
  })]

  depends_on = [helm_release.argocd]
}
