from flask import Blueprint, request, g

from extensions import db
from models import User, Employer, Job, Application, FraudReport
from utils.responses import ok, fail
from middleware.auth import token_required, roles_required

admin_bp = Blueprint("admin", __name__, url_prefix="/api/admin")


@admin_bp.get("/dashboard")
@token_required
@roles_required("admin")
def dashboard():
    return ok({
        "total_users": User.query.count(),
        "total_employers": Employer.query.count(),
        "total_jobs": Job.query.count(),
        "total_applications": Application.query.count(),
        "suspicious_jobs": Job.query.filter(Job.review_status == "suspicious").count(),
        "open_fraud_reports": FraudReport.query.filter_by(status="open").count(),
    })


@admin_bp.get("/users")
@token_required
@roles_required("admin")
def list_users():
    users = User.query.order_by(User.created_at.desc()).limit(200).all()
    return ok({"users": [u.to_dict() for u in users]})


@admin_bp.get("/employers")
@token_required
@roles_required("admin")
def list_employers():
    employers = Employer.query.order_by(Employer.created_at.desc()).all()
    return ok({"employers": [
        {"id": e.id, "user_id": e.user_id, "company_name": e.company.name if e.company else None,
         "verification_status": e.verification_status}
        for e in employers
    ]})


@admin_bp.put("/employers/<int:employer_id>/verify")
@token_required
@roles_required("admin")
def verify_employer(employer_id):
    employer = Employer.query.get(employer_id)
    if not employer:
        return fail("Employer not found", 404)
    body = request.get_json(silent=True) or {}
    status = body.get("status", "verified")
    if status not in ("verified", "rejected", "pending"):
        return fail("Invalid status", 422)
    employer.verification_status = status
    db.session.commit()
    return ok(None, f"Employer status updated to {status}")


@admin_bp.get("/jobs")
@token_required
@roles_required("admin")
def list_jobs_admin():
    status_filter = request.args.get("review_status")
    query = Job.query
    if status_filter:
        query = query.filter(Job.review_status == status_filter)
    jobs = query.order_by(Job.created_at.desc()).limit(200).all()
    return ok({"jobs": [j.to_dict() for j in jobs]})


@admin_bp.put("/jobs/<int:job_id>/review")
@token_required
@roles_required("admin")
def review_job(job_id):
    job = Job.query.get(job_id)
    if not job:
        return fail("Job not found", 404)
    body = request.get_json(silent=True) or {}
    review_status = body.get("review_status")
    job_status = body.get("status")
    if review_status:
        job.review_status = review_status
    if job_status:
        job.status = job_status
    db.session.commit()
    return ok(None, "Job review updated")


@admin_bp.get("/reports")
@token_required
@roles_required("admin")
def fraud_reports():
    reports = FraudReport.query.order_by(FraudReport.created_at.desc()).all()
    return ok({"reports": [
        {"id": r.id, "job_id": r.job_id, "reported_by": r.reported_by,
         "reason": r.reason, "status": r.status, "created_at": r.created_at.isoformat()}
        for r in reports
    ]})
