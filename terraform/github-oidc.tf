# -----------------------------------------------------------------------------
# GitHub Actions OIDC federation (keyless deploy from main branch)
# -----------------------------------------------------------------------------

locals {
  github_oidc_url = "https://token.actions.githubusercontent.com"
  # Immutable subject form is required because the repo uses immutable subject claims
  # (owner ID 283625671, repo ID 1473316264); the legacy owner/repo form no longer matches.
  github_repo_sub = "repo:joaolmonteiro95@283625671/Ultimate-Agentic-DevOps-with-Claude-Code@1473316264:ref:refs/heads/main"
}

# If this provider already exists in the account, import it before applying:
#   terraform import aws_iam_openid_connect_provider.github <provider-arn>
resource "aws_iam_openid_connect_provider" "github" {
  url            = local.github_oidc_url
  client_id_list = ["sts.amazonaws.com"]

  # thumbprint_list is intentionally omitted: AWS validates GitHub's OIDC endpoint
  # against its own trusted CA library, so any thumbprint would be ignored.

  tags = local.common_tags
}

data "aws_iam_policy_document" "github_actions_trust" {
  statement {
    sid     = "AllowGitHubActionsMainBranchOnly"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Exact match on the subject: only pushes/workflows on refs/heads/main of this repo.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [local.github_repo_sub]
    }
  }
}

resource "aws_iam_role" "github_actions_deploy" {
  name               = "github-actions-deploy"
  description        = "Assumed by GitHub Actions via OIDC to sync the ${var.project_name} site to S3 and invalidate CloudFront."
  assume_role_policy = data.aws_iam_policy_document.github_actions_trust.json

  tags = local.common_tags
}

data "aws_iam_policy_document" "github_actions_deploy" {
  statement {
    sid       = "ListSiteBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.site.arn]
  }

  # DeleteObject is required for `aws s3 sync --delete`.
  statement {
    sid    = "ReadWriteSiteObjects"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:DeleteObject",
    ]
    resources = ["${aws_s3_bucket.site.arn}/*"]
  }

  statement {
    sid       = "InvalidateSiteCache"
    effect    = "Allow"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = [aws_cloudfront_distribution.site.arn]
  }
}

resource "aws_iam_role_policy" "github_actions_deploy" {
  name   = "github-actions-deploy-policy"
  role   = aws_iam_role.github_actions_deploy.id
  policy = data.aws_iam_policy_document.github_actions_deploy.json
}
