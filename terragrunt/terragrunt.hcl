locals {
  # Можно оставить пустым или убрать, так как мы не используем profile_name
  organization = {
    name: "innowise", 
  }

  # Automatically load account-level variables
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Automatically load region-level variables
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  # Extract the variables
  account_name = local.account_vars.locals.account_name
  account_id   = local.account_vars.locals.account_id
  region       = local.region_vars.locals.region
}

# Generate an AWS provider block
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    provider "aws" {
      region = "${local.region}"

      # СТРОКА PROFILE УДАЛЕНА!
      # Теперь Terraform будет брать ключи из терминала

      allowed_account_ids = ["${local.account_id}"]

      default_tags {
        tags = {
          Env       = "${local.account_name}",
          ManagedBy = "Terragrunt"
          Owner     = "Yauheni Filiuta"
        }
      }
    }
  EOF
}

# Automatically store tfstate files in an S3 bucket
remote_state {
  backend = "s3"
  config = {
    # СТРОКА PROFILE УДАЛЕНА!
    
    encrypt        = true
    
    # Задаем уникальное имя бакета.
    # Чтобы не путаться с переменными, лучше впишите сюда то же имя, 
    # что мы использовали раньше, или оставьте автоматическую генерацию:
    bucket         = "tg-state-yauheni-filiuta-${local.account_name}-${local.region}"
    
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.region
    dynamodb_table = "tg-locks-yauheni-${local.account_name}"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# Configure root level variables that all resources can inherit
inputs = merge(
  local.organization,
  local.account_vars.locals,
  local.region_vars.locals,
)