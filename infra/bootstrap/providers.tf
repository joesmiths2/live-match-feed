provider "aws" {
  profile             = "joe-personal"
  region              = "ap-southeast-2"
  allowed_account_ids = [var.personal_account_id]
}