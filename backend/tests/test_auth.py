from extensions import db
from models import Role


def _seed_roles():
    for name in ("job_seeker", "employer", "admin"):
        if not Role.query.filter_by(name=name).first():
            db.session.add(Role(name=name))
    db.session.commit()


def test_request_otp_invalid_mobile_rejected(client):
    resp = client.post("/api/auth/request-otp", json={"mobile_number": "123"})
    assert resp.status_code == 422
    assert resp.get_json()["success"] is False


def test_full_otp_login_flow_dev_mode(app, client):
    with app.app_context():
        _seed_roles()

    mobile = "9876543210"
    otp_resp = client.post("/api/auth/request-otp", json={"mobile_number": mobile})
    assert otp_resp.status_code == 200
    otp_body = otp_resp.get_json()
    assert otp_body["data"]["dev_mode"] is True
    dev_otp = otp_body["data"]["dev_otp"]

    verify_resp = client.post(
        "/api/auth/verify-otp",
        json={"mobile_number": mobile, "otp": dev_otp, "role": "job_seeker"},
    )
    assert verify_resp.status_code == 200
    data = verify_resp.get_json()["data"]
    assert "access_token" in data
    assert "refresh_token" in data
    assert data["user"]["mobile_number"] == mobile
    assert "job_seeker" in data["user"]["roles"]


def test_verify_otp_with_wrong_code_fails(app, client):
    with app.app_context():
        _seed_roles()

    mobile = "9876500000"
    client.post("/api/auth/request-otp", json={"mobile_number": mobile})

    resp = client.post(
        "/api/auth/verify-otp",
        json={"mobile_number": mobile, "otp": "000000", "role": "job_seeker"},
    )
    assert resp.status_code == 401


def test_profile_requires_auth(client):
    resp = client.get("/api/profile")
    assert resp.status_code == 401
