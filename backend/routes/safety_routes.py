from flask import Blueprint, request, g

from extensions import db
from models import SafetyPreference, Job, Employer
from utils.responses import ok, fail
from middleware.auth import token_required

safety_bp = Blueprint("safety", __name__, url_prefix="/api/safety")


@safety_bp.get("/preferences")
@token_required
def get_preferences():
    user = g.current_user
    pref = SafetyPreference.query.filter_by(user_id=user.id).first()
    if not pref:
        return ok({"max_travel_distance_km": 15, "verified_employers_only": True, "preferred_work_area": None})
    return ok({
        "max_travel_distance_km": pref.max_travel_distance_km,
        "verified_employers_only": pref.verified_employers_only,
        "preferred_work_area": pref.preferred_work_area,
    })


@safety_bp.put("/preferences")
@token_required
def update_preferences():
    user = g.current_user
    body = request.get_json(silent=True) or {}
    pref = SafetyPreference.query.filter_by(user_id=user.id).first()
    if not pref:
        pref = SafetyPreference(user_id=user.id)
        db.session.add(pref)

    for field in ("max_travel_distance_km", "verified_employers_only", "preferred_work_area"):
        if field in body:
            setattr(pref, field, body[field])

    db.session.commit()
    return ok(None, "Safety preferences updated")


@safety_bp.get("/jobs")
@token_required
def safety_focused_jobs():
    """Jobs filtered/prioritized by the user's safety preferences.
    NOTE: verification status reflects documents reviewed by SkillMatch AI
    admins; it does not guarantee the safety of any specific workplace or
    commute route."""
    from ai.recommender import _haversine_km

    user = g.current_user
    pref = SafetyPreference.query.filter_by(user_id=user.id).first()
    max_distance = pref.max_travel_distance_km if pref else 15
    verified_only = pref.verified_employers_only if pref else True

    lat = request.args.get("lat", type=float)
    lng = request.args.get("lng", type=float)

    query = Job.query.filter(Job.status == "active", Job.review_status != "suspicious")
    if verified_only:
        query = query.join(Employer).filter(Employer.verification_status == "verified")

    jobs = query.all()
    results = []
    for j in jobs:
        d = j.to_dict()
        if lat is not None and lng is not None and j.latitude is not None:
            dist = _haversine_km(lat, lng, float(j.latitude), float(j.longitude))
            if dist is not None:
                if dist > max_distance:
                    continue
                d["distance_km"] = round(dist, 1)
        results.append(d)

    return ok({
        "jobs": results,
        "disclaimer": "Verified-employer status is based on document review and is not a guarantee of "
                       "workplace or route safety. Always share your location with someone you trust "
                       "before an in-person interview.",
    })
