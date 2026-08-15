"""
SkillMatch AI — Recommendation Engine
--------------------------------------
Computes a genuine match score between a job seeker and each active job
using TF-IDF vectorization + cosine similarity over combined text
(skills + education + experience), blended with an explicit location
and experience-years score. All scores are calculated at request time
from real data — nothing is hardcoded.
"""
import math
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# Weights for the final blended score. Must sum to 1.0
WEIGHTS = {
    "skills": 0.45,
    "experience": 0.15,
    "education": 0.15,
    "location": 0.25,
}


def _haversine_km(lat1, lon1, lat2, lon2):
    if None in (lat1, lon1, lat2, lon2):
        return None
    R = 6371.0
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlambda = math.radians(lon2 - lon1)
    a = math.sin(dphi / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dlambda / 2) ** 2
    return 2 * R * math.asin(math.sqrt(a))


def _build_user_text(user_skills, education_list, experience_list):
    skills_text = " ".join(user_skills)
    edu_text = " ".join(
        f"{e.get('degree','')} {e.get('field_of_study','')}" for e in education_list
    )
    exp_text = " ".join(
        f"{e.get('job_title','')} {e.get('description','')}" for e in experience_list
    )
    return skills_text, edu_text, exp_text


def _tfidf_similarity(text_a: str, text_b: str) -> float:
    text_a = (text_a or "").strip()
    text_b = (text_b or "").strip()
    if not text_a or not text_b:
        return 0.0
    try:
        vectorizer = TfidfVectorizer(stop_words="english")
        matrix = vectorizer.fit_transform([text_a, text_b])
        sim = cosine_similarity(matrix[0:1], matrix[1:2])[0][0]
        return float(max(0.0, min(1.0, sim)))
    except ValueError:
        # e.g. text contains only stop words
        return 0.0


def score_job_for_user(user_profile: dict, job: dict) -> dict:
    """
    user_profile = {
        "skills": [str,...],
        "education": [{"degree":..,"field_of_study":..}, ...],
        "experience": [{"job_title":..,"description":..}, ...],
        "total_experience_years": float,
        "latitude": float|None, "longitude": float|None,
        "preferred_distance_km": int,
    }
    job = {
        "required_skills": str, "required_education": str,
        "required_experience_years": float,
        "latitude": float|None, "longitude": float|None,
    }
    Returns dict with skills_score, education_score, experience_score,
    location_score, match_score (all 0-100).
    """
    skills_text, edu_text, exp_text = _build_user_text(
        user_profile.get("skills", []),
        user_profile.get("education", []),
        user_profile.get("experience", []),
    )

    skills_score = _tfidf_similarity(skills_text, job.get("required_skills", "")) * 100
    education_score = _tfidf_similarity(edu_text, job.get("required_education", "")) * 100

    # Experience: compare years directly (not purely text) — closer/greater is better
    req_years = float(job.get("required_experience_years") or 0)
    user_years = float(user_profile.get("total_experience_years") or 0)
    if req_years <= 0:
        experience_score = 100.0 if user_years >= 0 else 0.0
    else:
        experience_score = max(0.0, min(100.0, (user_years / req_years) * 100))
    # Also fold in a text similarity for role relevance
    exp_text_score = _tfidf_similarity(exp_text, job.get("required_skills", "")) * 100
    experience_score = round((experience_score * 0.6) + (exp_text_score * 0.4), 2)

    # Location: distance decays score linearly to 0 at preferred_distance_km
    distance_km = _haversine_km(
        user_profile.get("latitude"), user_profile.get("longitude"),
        job.get("latitude"), job.get("longitude"),
    )
    preferred_distance = user_profile.get("preferred_distance_km") or 25
    if distance_km is None:
        location_score = 50.0  # unknown location — neutral score
    elif distance_km <= preferred_distance:
        location_score = round(100 - (distance_km / max(preferred_distance, 1)) * 100, 2)
    else:
        location_score = 0.0

    match_score = (
        skills_score * WEIGHTS["skills"]
        + experience_score * WEIGHTS["experience"]
        + education_score * WEIGHTS["education"]
        + location_score * WEIGHTS["location"]
    )

    return {
        "skills_score": round(skills_score, 2),
        "education_score": round(education_score, 2),
        "experience_score": round(experience_score, 2),
        "location_score": round(location_score, 2),
        "match_score": round(match_score, 2),
        "distance_km": round(distance_km, 1) if distance_km is not None else None,
    }


def rank_jobs_for_user(user_profile: dict, jobs: list) -> list:
    """jobs: list of dicts each containing 'id' plus the fields score_job_for_user needs.
    Returns jobs sorted by match_score desc, each annotated with score breakdown.
    """
    scored = []
    for job in jobs:
        breakdown = score_job_for_user(user_profile, job)
        scored.append({**job, **breakdown})
    scored.sort(key=lambda j: j["match_score"], reverse=True)
    return scored
