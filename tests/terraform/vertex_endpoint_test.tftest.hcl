# Test Vertex AI endpoint module planning

mock_provider "google" {}

variables {
  project_id            = "test-mlops-project-12345"
  region                = "us-central1"
  endpoint_display_name = "test-iris-endpoint"
}

run "plan_vertex_endpoint" {
  command = plan

  module {
    source = "./modules/vertex-endpoint"
  }

  assert {
    condition     = google_vertex_ai_endpoint.endpoint.display_name == "test-iris-endpoint"
    error_message = "Endpoint display name did not match input variable"
  }

  assert {
    condition     = google_vertex_ai_endpoint.endpoint.location == "us-central1"
    error_message = "Endpoint location did not match input region"
  }

  assert {
    condition     = output.endpoint_network == null
    error_message = "Endpoint network should default to null for public endpoint"
  }
}
