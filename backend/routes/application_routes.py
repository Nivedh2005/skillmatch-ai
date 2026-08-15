from flask import Blueprint, request, g

from extensions import db
from models import Application, SavedJob, Job, Notification, Employer
from utils.responses import ok, fail
from middleware.auth import token_required, roles_required

applications_bp = Blueprint("applications", __name__, url_prefix="/api")


@applications_bp.post("/jobs/<int:job_id>/apply")
@token_required
@roles_required("job_seeker")
def apply_to_job(job_id):
    user = g.current_user
    job = Job.query.get(job_id)
    if not job or job.status != "active":
        return fail("Job not found or no longer active", 404)

    existing = Application.query.filter_by(user_id=user.id, job_id=job_id).first()
    if existing:
        return fail("You have already applied to this job", 409)

    body = request.get_json(silent=True) or {}
    application = Application(user_id=user.id, job_id=job_id, resume_id=body.get("resume_id"))
    db.session.add(application)

    employer = Employer.query.get(job.employer_id)
    if employer:
        db.session.add(Notification(
            user_id=employer.user_id,
            title="New application received",
            body=f"A candidate applied to '{job.title}'.",
            type="application",
        ))

    db.session.commit()
    return ok({"application_id": application.id, "status": application.status}, "Application submitted", 201)


@applications_bp.get("/applications")
@token_required
def list_applications():
    user = g.current_user
    apps = Application.query.filter_by(user_id=user.id).order_by(Application.applied_at.desc()).all()
    return ok({
        "applications": [
            {
                "id": a.id, "job_id": a.job_id, "job_title": a.job.title if a.job else None,
                "status": a.status, "applied_at": a.applied_at.isoformat(),
                "updated_at": a.updated_at.isoformat(),
            }
            for a in apps
        ]
    })


@applications_bp.get("/applications/<int:application_id>")
@token_required
def get_application(application_id):
    user = g.current_user
    app_ = Application.query.filter_by(id=application_id, user_id=user.id).first()
    if not app_:
        return fail("Application not found", 404)
    return ok({
        "id": app_.id, "job": app_.job.to_dict() if app_.job else None,
        "status": app_.status, "applied_at": app_.applied_at.isoformat(),
        "updated_at": app_.updated_at.isoformat(),
    })


@applications_bp.get("/saved-jobs")
@token_required
def list_saved_jobs():
    user = g.current_user
    saved = SavedJob.query.filter_by(user_id=user.id).order_by(SavedJob.saved_at.desc()).all()
    return ok({"saved_jobs": [s.job.to_dict() for s in saved if s.job]})


@applications_bp.post("/jobs/<int:job_id>/save")
@token_required
def save_job(job_id):
    user = g.current_user
    job = Job.query.get(job_id)
    if not job:
        return fail("Job not found", 404)
    existing = SavedJob.query.filter_by(user_id=user.id, job_id=job_id).first()
    if existing:
        return ok(None, "Job already saved")
    db.session.add(SavedJob(user_id=user.id, job_id=job_id))
    db.session.commit()
    return ok(None, "Job saved", 201)


@applications_bp.delete("/jobs/<int:job_id>/save")
@token_required
def unsave_job(job_id):
    user = g.current_user
    SavedJob.query.filter_by(user_id=user.id, job_id=job_id).delete()
    db.session.commit()
    return ok(None, "Job removed from saved list")
