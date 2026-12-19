# Test IAM module planning and WIF configuration

mock_provider "google" {}

override_resource {
  target = google_service_account.vertex_ai
  values = {
    name  = "projects/test-mlops-project-12345/serviceAccounts/test-mlops-vertex-sa@test-mlops-project-12345.iam.gserviceaccount.com"
    email = "test-mlops-vertex-sa@test-mlops-project-12345.iam.gserviceaccount.com"
  }
}

override_resource {
  target = google_service_account.cicd
  values = {
    name  = "projects/test-mlops-project-12345/serviceAccounts/test-mlops-cicd-sa@test-mlops-project-12345.iam.gserviceaccount.com"
    email = "test-mlops-cicd-sa@test-mlops-project-12345.iam.gserviceaccount.com"
  }
}

variables {
  project_id  = "test-mlops-project-12345"
  name_prefix = "test-mlops"
  github_org  = "test-org"
  github_repo = "test-repo"
}

run "plan_iam" {
  command = apply

  module {
    source = "./modules/iam"
  }

  assert {
    condition     = output.vertex_sa_email == "test-mlops-vertex-sa@test-mlops-project-12345.iam.gserviceaccount.com"
    error_message = "Vertex AI SA email output did not match expected format"
  }

  assert {
    condition     = output.cicd_sa_email == "test-mlops-cicd-sa@test-mlops-project-12345.iam.gserviceaccount.com"
    error_message = "CI/CD SA email output did not match expected format"
  }

  assert {
    condition     = length(output.wif_provider_name) > 0
    error_message = "WIF provider name must not be empty"
  }
}
