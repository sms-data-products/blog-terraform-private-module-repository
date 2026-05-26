terraform {
  # Strictly pin to 1.5.7 to avoid accidental upgrade to BSL versions (1.6+)
  required_version = "= 1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
