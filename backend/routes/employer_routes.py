from flask import Blueprint, request, g

from extensions import db
from models import Employer, Company, Job, Application
from utils.responses import ok, fail
from middleware.auth import token_required, roles_required

employer_bp = Blueprint("employer", __name__, url_prefix="/api/employer")


@employer_bp.get("/profile")
@token_required
@roles_required("employer")
def get_employer_profile():
    user = g.current_user
    employer = Employer.query.filter_by(user_id=user.id).first()
    if not employer:
        return fail("Employer profile not found", 404)
    return ok({
        "id": employer.id,
        "designation": employer.designation,
        "verification_status": employer.verification_status,
        "company": {
            "id": employer.company.id, "name": employer.company.name,
            "website": employer.company.website, "description": employer.company.description,
        } if employer.company else None,
    })


@employer_bp.put("/profile")
@token_required
@roles_required("employer")
def update_employer_profile():
    user = g.current_user
    employer = Employer.query.filter_by(user_id=user.id).first()
    if not employer:
        return fail("Employer profile not found", 404)

    body = request.get_json(silent=True) or {}
    if "designation" in body:
        employer.designation = body["designation"]

    company = employer.company
    if not company and body.get("company_name"):
        company = Company(name=body["company_name"])
        db.session.add(company)
        db.session.flush()
        employer.company_id = company.id

    if company:
        for field in ("name", "website", "description"):
            key = "company_name" if field == "name" else field
            if key in body:
                setattr(company, field, body[key])

    db.session.commit()
    return ok(None, "Employer profile updated")


@employer_bp.get("/jobs")
@token_required
@roles_required("employer")
def employer_jobs():
    user = g.current_user
    employer = Employer.query.filter_by(user_id=user.id).first()
    if not employer:
        return fail("Employer profile not found", 404)
    jobs = Job.query.filter_by(employer_id=employer.id).order_by(Job.created_at.desc()).all()
    return ok({"jobs": [j.to_dict() for j in jobs]})


@employer_bp.get("/applications")
@token_required
@roles_required("employer")
def employer_applications():
    user = g.current_user
    employer = Employer.query.filter_by(user_id=user.id).first()
    if not employer:
        return fail("Employer profile not found", 404)

    job_ids = [j.id for j in Job.query.filter_by(employer_id=employer.id).all()]
    apps = Application.query.filter(Application.job_id.in_(job_ids)).order_by(Application.applied_at.desc()).all() \
        if job_ids else []

    return ok({"applications": [
        {"id": a.id, "job_id": a.job_id, "job_title": a.job.title if a.job else None,
         "applicant_user_id": a.user_id, "status": a.status, "applied_at": a.applied_at.isoformat()}
        for a in apps
    ]})
