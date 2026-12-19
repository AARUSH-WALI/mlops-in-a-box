# Test monitoring module planning

mock_provider "google" {}
mock_provider "archive" {}

variables {
  project_id           = "test-mlops-project-12345"
  region               = "us-central1"
  alert_email          = "alerts@example.com"
  name_prefix          = "test-mlops"
  enable_drift_check   = false
  enable_auto_shutdown = false
}

run "plan_monitoring" {
  command = apply

  module {
    source = "./modules/monitoring"
  }

  assert {
    condition     = output.notification_channel_id != null
    error_message = "Notification channel ID must be present"
  }

  assert {
    condition     = output.dashboard_id != null
    error_message = "Operational dashboard ID must be present"
  }

  assert {
    condition     = output.drift_check_function_url == null
    error_message = "Drift check URL should be null when disabled"
  }

  assert {
    condition     = output.auto_shutdown_function_url == null
    error_message = "Auto-shutdown URL should be null when disabled"
  }
}
