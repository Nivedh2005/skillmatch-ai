from flask import Blueprint, request, g
from sqlalchemy import or_

from extensions import db
from models import Job, Employer, JobCategory
from utils.responses import ok, fail
from middleware.auth import token_required, roles_required
from ai.spam_detector import analyze_job

jobs_bp = Blueprint("jobs", __name__, url_prefix="/api/jobs")


@jobs_bp.get("")
def list_jobs():
    q = request.args.get("q", "").strip()
    category = request.args.get("category")
    employment_type = request.args.get("employment_type")
    work_mode = request.args.get("work_mode")
    verified_only = request.args.get("verified_only") == "true"
    page = max(int(request.args.get("page", 1)), 1)
    per_page = min(int(request.args.get("per_page", 20)), 50)

    query = Job.query.filter(Job.status == "active", Job.review_status != "suspicious")

    if q:
        like = f"%{q}%"
        query = query.filter(
            or_(Job.title.ilike(like), Job.description.ilike(like), Job.required_skills.ilike(like))
        )
    if category:
        query = query.join(JobCategory, isouter=True).filter(JobCategory.name == category)
    if employment_type:
        query = query.filter(Job.employment_type == employment_type)
    if work_mode:
        query = query.filter(Job.work_mode == work_mode)
    if verified_only:
        query = query.join(Employer).filter(Employer.verification_status == "verified")

    total = query.count()
    jobs = query.order_by(Job.created_at.desc()).offset((page - 1) * per_page).limit(per_page).all()

    return ok({
        "jobs": [j.to_dict() for j in jobs],
        "page": page,
        "per_page": per_page,
        "total": total,
    })


@jobs_bp.get("/nearby")
@token_required
def nearby_jobs():
    from ai.recommender import _haversine_km

    lat = request.args.get("lat", type=float)
    lng = request.args.get("lng", type=float)
    radius_km = request.args.get("radius_km", default=25, type=float)

    if lat is None or lng is None:
        return fail("lat and lng query params are required", 422)

    jobs = Job.query.filter(Job.status == "active", Job.review_status != "suspicious").all()
    results = []
    for j in jobs:
        if j.latitude is None or j.longitude is None:
            continue
        dist = _haversine_km(lat, lng, float(j.latitude), float(j.longitude))
        if dist is not None and dist <= radius_km:
            d = j.to_dict()
            d["distance_km"] = round(dist, 1)
            results.append(d)

    results.sort(key=lambda j: j["distance_km"])
    return ok({"jobs": results})


@jobs_bp.get("/<int:job_id>")
def get_job(job_id):
    job = Job.query.get(job_id)
    if not job:
        return fail("Job not found", 404)
    return ok(job.to_dict())


@jobs_bp.post("")
@token_required
@roles_required("employer")
def create_job():
    user = g.current_user
    employer = Employer.query.filter_by(user_id=user.id).first()
    if not employer:
        return fail("Employer profile not found", 404)

    body = request.get_json(silent=True) or {}
    required = ["title", "description"]
    missing = [f for f in required if not body.get(f)]
    if missing:
        return fail(f"Missing required fields: {', '.join(missing)}", 422)

    analysis = analyze_job(
        body.get("title", ""), body.get("description", ""), body.get("required_skills", ""),
        salary_min=body.get("salary_min"), salary_max=body.get("salary_max"),
    )

    job = Job(
        employer_id=employer.id,
        company_id=employer.company_id,
        category_id=body.get("category_id"),
        title=body["title"],
        description=body["description"],
        required_skills=body.get("required_skills", ""),
        required_education=body.get("required_education"),
        required_experience_years=body.get("required_experience_years", 0),
        salary_min=body.get("salary_min"),
        salary_max=body.get("salary_max"),
        employment_type=body.get("employment_type", "full_time"),
        work_mode=body.get("work_mode", "onsite"),
        location_text=body.get("location_text"),
        latitude=body.get("latitude"),
        longitude=body.get("longitude"),
        closing_date=body.get("closing_date"),
        review_status=analysis["classification"],
        risk_score=analysis["risk_score"],
    )
    db.session.add(job)
    db.session.commit()

    result = job.to_dict()
    result["spam_analysis"] = analysis
    return ok(result, "Job posted successfully", 201)


@jobs_bp.put("/<int:job_id>")
@token_required
@roles_required("employer")
def update_job(job_id):
    user = g.current_user
    employer = Employer.query.filter_by(user_id=user.id).first()
    job = Job.query.get(job_id)
    if not job or not employer or job.employer_id != employer.id:
        return fail("Job not found", 404)

    body = request.get_json(silent=True) or {}
    for field in ("title", "description", "required_skills", "required_education",
                  "required_experience_years", "salary_min", "salary_max", "employment_type",
                  "work_mode", "location_text", "latitude", "longitude", "closing_date", "status"):
        if field in body:
            setattr(job, field, body[field])

    db.session.commit()
    return ok(job.to_dict(), "Job updated successfully")


@jobs_bp.delete("/<int:job_id>")
@token_required
@roles_required("employer")
def delete_job(job_id):
    user = g.current_user
    employer = Employer.query.filter_by(user_id=user.id).first()
    job = Job.query.get(job_id)
    if not job or not employer or job.employer_id != employer.id:
        return fail("Job not found", 404)

    db.session.delete(job)
    db.session.commit()
    return ok(None, "Job deleted successfully")
