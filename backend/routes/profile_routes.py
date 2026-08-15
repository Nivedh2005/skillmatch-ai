from flask import Blueprint, request, g

from extensions import db
from models import UserProfile, Skill, UserSkill, Education, Experience
from utils.responses import ok, fail
from middleware.auth import token_required

profile_bp = Blueprint("profile", __name__, url_prefix="/api/profile")


@profile_bp.get("")
@token_required
def get_profile():
    user = g.current_user
    profile = user.profile
    skills = [us.skill.name for us in UserSkill.query.filter_by(user_id=user.id).all()]
    education = [
        {"degree": e.degree, "institution": e.institution, "field_of_study": e.field_of_study,
         "start_year": e.start_year, "end_year": e.end_year}
        for e in Education.query.filter_by(user_id=user.id).all()
    ]
    experience = [
        {"job_title": e.job_title, "company_name": e.company_name,
         "start_date": e.start_date.isoformat() if e.start_date else None,
         "end_date": e.end_date.isoformat() if e.end_date else None,
         "is_current": e.is_current, "description": e.description}
        for e in Experience.query.filter_by(user_id=user.id).all()
    ]

    data = {
        **user.to_dict(),
        "profile": profile.to_dict() if profile else None,
        "skills": skills,
        "education": education,
        "experience": experience,
    }
    return ok(data)


@profile_bp.put("")
@token_required
def update_profile():
    user = g.current_user
    body = request.get_json(silent=True) or {}

    if "full_name" in body:
        user.full_name = body["full_name"]
    if "email" in body:
        user.email = body["email"]
    if "gender" in body:
        user.gender = body["gender"]
    if "preferred_language" in body:
        user.preferred_language = body["preferred_language"]

    profile = user.profile
    if not profile:
        profile = UserProfile(user_id=user.id)
        db.session.add(profile)

    for field in ("location_text", "latitude", "longitude", "preferred_category",
                  "preferred_salary_min", "preferred_salary_max", "preferred_distance_km",
                  "employment_type", "work_mode", "languages"):
        if field in body:
            setattr(profile, field, body[field])

    if "skills" in body and isinstance(body["skills"], list):
        UserSkill.query.filter_by(user_id=user.id).delete()
        for skill_name in body["skills"]:
            skill = Skill.query.filter_by(name=skill_name).first()
            if not skill:
                skill = Skill(name=skill_name)
                db.session.add(skill)
                db.session.flush()
            db.session.add(UserSkill(user_id=user.id, skill_id=skill.id))

    db.session.commit()
    return ok(None, "Profile updated successfully")
