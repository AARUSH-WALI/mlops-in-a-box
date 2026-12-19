"""Unit tests for mlbox helper commands (cost, version, status, deploy, destroy)."""

from typer.testing import CliRunner
from mlbox.__main__ import app
from mlbox.config import MLBoxConfig, save_config

runner = CliRunner()


def test_version_flag():
    result = runner.invoke(app, ["--version"])
    assert result.exit_code == 0
    assert "0.1.0" in result.output


def test_cost_command():
    result = runner.invoke(app, ["cost"])
    assert result.exit_code == 0
    assert "Estimated GCP Monthly Costs" in result.output
    assert "Vertex AI Endpoint" in result.output
    assert "Auto-shutdown is enabled by default" in result.output


def test_status_command():
    result = runner.invoke(app, ["status"])
    assert result.exit_code == 0
    assert "Deployment Status" in result.output


def test_deploy_requires_init(monkeypatch, tmp_path):
    monkeypatch.chdir(tmp_path)
    result = runner.invoke(app, ["deploy", "--auto-approve"])
    assert result.exit_code == 1
    assert "No .mlbox.json configuration found" in result.output


def test_deploy_runs_init_and_apply(monkeypatch, tmp_path):
    monkeypatch.chdir(tmp_path)
    save_config(MLBoxConfig(project_id="test-proj", region="us-central1"), tmp_path)

    calls = []

    class FakeRunner:
        def __init__(self, cwd):
            self.cwd = cwd

        def ensure_installed(self):
            return True

        def init(self):
            calls.append("init")
            return True

        def apply(self, auto_approve=False):
            calls.append(("apply", auto_approve))
            return True

        def get_outputs(self):
            return {"vertex_endpoint_id": "ep-123"}

    monkeypatch.setattr("mlbox.commands.deploy.TerraformRunner", FakeRunner)
    result = runner.invoke(app, ["deploy", "--auto-approve"])
    assert result.exit_code == 0
    assert calls == ["init", ("apply", True)]
    assert "ep-123" in result.output


def test_destroy_auto_approve(monkeypatch, tmp_path):
    monkeypatch.chdir(tmp_path)

    class FakeRunner:
        def __init__(self, cwd):
            self.cwd = cwd

        def ensure_installed(self):
            return True

        def destroy(self, auto_approve=False):
            return auto_approve

    monkeypatch.setattr("mlbox.commands.destroy.TerraformRunner", FakeRunner)
    result = runner.invoke(app, ["destroy", "--auto-approve"])
    assert result.exit_code == 0
    assert "All resources destroyed" in result.output

