from flask import Blueprint, g

from extensions import db
from models import Job, UserSkill, Education, Experience, Recommendation
from utils.responses import ok, fail
from middleware.auth import token_required
from ai.recommender import rank_jobs_for_user

recommendations_bp = Blueprint("recommendations", __name__, url_prefix="/api/recommendations")


def _build_user_profile_dict(user):
    profile = user.profile
    skills = [us.skill.name for us in UserSkill.query.filter_by(user_id=user.id).all()]
    education = [
        {"degree": e.degree, "field_of_study": e.field_of_study}
        for e in Education.query.filter_by(user_id=user.id).all()
    ]
    experience_rows = Experience.query.filter_by(user_id=user.id).all()
    experience = [
        {"job_title": e.job_title, "description": e.description or ""}
        for e in experience_rows
    ]

    total_years = 0.0
    for e in experience_rows:
        if e.start_date:
            from datetime import date
            end = e.end_date or date.today()
            total_years += max((end - e.start_date).days / 365.25, 0)

    return {
        "skills": skills,
        "education": education,
        "experience": experience,
        "total_experience_years": round(total_years, 1),
        "latitude": float(profile.latitude) if profile and profile.latitude else None,
        "longitude": float(profile.longitude) if profile and profile.longitude else None,
        "preferred_distance_km": profile.preferred_distance_km if profile else 25,
    }


def _generate_recommendations(user, limit=20):
    user_profile = _build_user_profile_dict(user)
    active_jobs = Job.query.filter(Job.status == "active", Job.review_status != "suspicious").all()

    job_dicts = [{
        "id": j.id,
        "required_skills": j.required_skills or "",
        "required_education": j.required_education or "",
        "required_experience_years": float(j.required_experience_years or 0),
        "latitude": float(j.latitude) if j.latitude is not None else None,
        "longitude": float(j.longitude) if j.longitude is not None else None,
        "_job_obj": j,
    } for j in active_jobs]

    ranked = rank_jobs_for_user(user_profile, job_dicts)

    Recommendation.query.filter_by(user_id=user.id).delete()
    for r in ranked:
        db.session.add(Recommendation(
            user_id=user.id, job_id=r["id"], match_score=r["match_score"],
            skills_score=r["skills_score"], experience_score=r["experience_score"],
            education_score=r["education_score"], location_score=r["location_score"],
        ))
    db.session.commit()

    results = []
    for r in ranked[:limit]:
        job_dict = r["_job_obj"].to_dict(match_score=r["match_score"])
        job_dict["why_this_job"] = {
            "skills_match": r["skills_score"],
            "experience_match": r["experience_score"],
            "education_match": r["education_score"],
            "location_match": r["location_score"],
            "distance_km": r.get("distance_km"),
        }
        results.append(job_dict)
    return results


@recommendations_bp.get("")
@token_required
def get_recommendations():
    results = _generate_recommendations(g.current_user)
    return ok({"recommendations": results})


@recommendations_bp.post("/refresh")
@token_required
def refresh_recommendations():
    results = _generate_recommendations(g.current_user)
    return ok({"recommendations": results}, "Recommendations refreshed")
