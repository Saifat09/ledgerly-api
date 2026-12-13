from app import create_app


def test_health_reports_ok_and_version(monkeypatch):
    monkeypatch.setenv("APP_VERSION", "v9.9.9")
    client = create_app().test_client()
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.get_json() == {"status": "ok", "version": "v9.9.9"}
