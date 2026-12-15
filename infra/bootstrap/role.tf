locals {
  github_repo = "joesmiths2/live-match-feed"
}

data "aws_iam_policy_document" "github_trust" {
  statement {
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

    # These subjects only match the triggers in .github/workflows/ci.yml
    # (push to main, pull_request). Fork PRs get no OIDC token on a public
    # repo; revisit if the repo goes private and "send write tokens to
    # workflows from pull requests" is turned on.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${local.github_repo}:pull_request",
        "repo:${local.github_repo}:ref:refs/heads/main",
      ]
    }
  }
}

# The role name is also written in .github/workflows/ci.yml (aws-identity
# job). Change both together.
resource "aws_iam_role" "github_ci" {
  name               = "live-match-feed-github-ci"
  assume_role_policy = data.aws_iam_policy_document.github_trust.json
}