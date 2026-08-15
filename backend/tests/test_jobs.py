import json

from extensions import db
from models import Role, User, UserRole, Employer, Company


def _login_as(client, mobile, role):
    client.post("/api/auth/request-otp", json={"mobile_number": mobile})
    from models import OtpVerification
    record = OtpVerification.query.filter_by(mobile_number=mobile).order_by(
        OtpVerification.created_at.desc()
    ).first()
    # Recover the dev OTP via a second request (dev mode echoes it back)
    resp = client.post("/api/auth/request-otp", json={"mobile_number": mobile})
    dev_otp = resp.get_json()["data"]["dev_otp"]

    verify = client.post(
        "/api/auth/verify-otp",
        json={"mobile_number": mobile, "otp": dev_otp, "role": role},
    )
    return verify.get_json()["data"]["access_token"]


def _seed_roles():
    for name in ("job_seeker", "employer", "admin"):
        if not Role.query.filter_by(name=name).first():
            db.session.add(Role(name=name))
    db.session.commit()


def test_job_list_public_and_empty_initially(client, app):
    with app.app_context():
        _seed_roles()
    resp = client.get("/api/jobs")
    assert resp.status_code == 200
    assert resp.get_json()["data"]["jobs"] == []


def test_employer_can_post_genuine_job(app, client):
    with app.app_context():
        _seed_roles()
    token = _login_as(client, "9111111111", "employer")

    with app.app_context():
        user = User.query.filter_by(mobile_number="9111111111").first()
        company = Company(name="Test Co")
        db.session.add(company)
        db.session.flush()
        employer = Employer(user_id=user.id, company_id=company.id, verification_status="verified")
        db.session.add(employer)
        db.session.commit()

    resp = client.post(
        "/api/jobs",
        headers={"Authorization": f"Bearer {token}"},
        json={
            "title": "Backend Developer",
            "description": "Build REST APIs with Flask and MySQL for our platform.",
            "required_skills": "Python, Flask, SQL",
            "salary_min": 25000,
            "salary_max": 40000,
        },
    )
    assert resp.status_code == 201
    body = resp.get_json()["data"]
    assert body["spam_analysis"]["classification"] == "genuine"


def test_employer_suspicious_job_flagged(app, client):
    with app.app_context():
        _seed_roles()
    token = _login_as(client, "9222222222", "employer")

    with app.app_context():
        user = User.query.filter_by(mobile_number="9222222222").first()
        company = Company(name="Suspicious Co")
        db.session.add(company)
        db.session.flush()
        employer = Employer(user_id=user.id, company_id=company.id, verification_status="pending")
        db.session.add(employer)
        db.session.commit()

    resp = client.post(
        "/api/jobs",
        headers={"Authorization": f"Bearer {token}"},
        json={
            "title": "Work from home job",
            "description": "Guaranteed job 100% selection no interview needed, pay registration fee "
                            "to confirm, share your bank OTP to activate salary account.",
            "required_skills": "",
        },
    )
    assert resp.status_code == 201
    body = resp.get_json()["data"]
    assert body["spam_analysis"]["risk_score"] > 30
    assert body["spam_analysis"]["classification"] in ("suspicious", "requires_review")
