data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_secretsmanager_secret" "this" {
  #checkov:skip=CKV2_AWS_57:Deferred, review before production: values are set outside Terraform and need per-secret rotation.
  for_each                = toset(var.secrets)
  name                    = "${var.name_prefix}/${each.key}"
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = var.recovery_window_in_days

  dynamic "replica" {
    for_each = toset(var.replica_regions)
    content {
      region = replica.value
    }
  }

  tags = var.tags
}

# ---- External Secrets Operator reads the secrets through EKS Pod Identity ----
data "aws_iam_policy_document" "eso_assume" {
  count = var.create_eso_role ? 1 : 0
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eso" {
  count              = var.create_eso_role ? 1 : 0
  name               = coalesce(var.role_name, "${replace(var.name_prefix, "/", "-")}-external-secrets")
  assume_role_policy = data.aws_iam_policy_document.eso_assume[0].json
  tags               = var.tags
}

data "aws_iam_policy_document" "eso" {
  count = var.create_eso_role ? 1 : 0

  statement {
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
    resources = ["arn:aws:secretsmanager:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:secret:${var.name_prefix}/*"]
  }
  dynamic "statement" {
    for_each = var.kms_key_arn == null ? [] : [1]
    content {
      actions   = ["kms:Decrypt"]
      resources = [var.kms_key_arn]
    }
  }
}

resource "aws_iam_role_policy" "eso" {
  count  = var.create_eso_role ? 1 : 0
  role   = aws_iam_role.eso[0].id
  policy = data.aws_iam_policy_document.eso[0].json
}

resource "aws_eks_pod_identity_association" "eso" {
  count           = var.create_eso_role ? 1 : 0
  cluster_name    = var.cluster_name
  namespace       = var.eso_namespace
  service_account = var.eso_service_account
  role_arn        = aws_iam_role.eso[0].arn
}
