import os
import uuid

from flask import Blueprint, request, g, current_app

from extensions import db
from models import Resume, Skill
from utils.responses import ok, fail
from utils.validators import allowed_file
from middleware.auth import token_required
from ai.resume_parser import parse_resume

resume_bp = Blueprint("resume", __name__, url_prefix="/api/resume")


@resume_bp.post("/upload")
@token_required
def upload_resume():
    user = g.current_user

    if "file" not in request.files:
        return fail("No file provided", 422)
    file = request.files["file"]
    if file.filename == "":
        return fail("No file selected", 422)

    allowed = current_app.config["ALLOWED_RESUME_EXTENSIONS"]
    if not allowed_file(file.filename, allowed):
        return fail(f"File type not allowed. Use: {', '.join(allowed)}", 422)

    file_bytes = file.read()
    max_bytes = current_app.config["MAX_CONTENT_LENGTH"]
    if len(file_bytes) > max_bytes:
        return fail(f"File exceeds max size of {current_app.config['MAX_UPLOAD_SIZE_MB']}MB", 413)

    upload_dir = current_app.config["UPLOAD_FOLDER"]
    os.makedirs(upload_dir, exist_ok=True)
    ext = file.filename.rsplit(".", 1)[1].lower()
    stored_name = f"{user.id}_{uuid.uuid4().hex}.{ext}"
    stored_path = os.path.join(upload_dir, stored_name)
    with open(stored_path, "wb") as f:
        f.write(file_bytes)

    known_skills = [s.name for s in Skill.query.all()]
    try:
        parsed = parse_resume(file_bytes, file.filename, known_skills)
    except Exception as exc:  # noqa: BLE001
        return fail(f"Could not process resume: {exc}", 422)

    Resume.query.filter_by(user_id=user.id).delete()
    resume = Resume(
        user_id=user.id,
        file_path=stored_path,
        original_filename=file.filename,
        extracted_text=parsed["text"][:20000],
        extracted_skills=", ".join(parsed["skills"]),
        extracted_education="\n".join(parsed["education"]),
        extracted_experience="\n".join(parsed["experience"]),
    )
    db.session.add(resume)
    db.session.commit()

    return ok({
        "resume_id": resume.id,
        "original_filename": resume.original_filename,
        "extracted_skills": parsed["skills"],
        "extracted_education": parsed["education"],
        "extracted_experience": parsed["experience"],
    }, "Resume uploaded and processed successfully", 201)


@resume_bp.get("")
@token_required
def get_resume():
    user = g.current_user
    resume = Resume.query.filter_by(user_id=user.id).order_by(Resume.uploaded_at.desc()).first()
    if not resume:
        return fail("No resume uploaded yet", 404)
    return ok({
        "resume_id": resume.id,
        "original_filename": resume.original_filename,
        "extracted_skills": resume.extracted_skills.split(", ") if resume.extracted_skills else [],
        "extracted_education": resume.extracted_education.split("\n") if resume.extracted_education else [],
        "extracted_experience": resume.extracted_experience.split("\n") if resume.extracted_experience else [],
        "uploaded_at": resume.uploaded_at.isoformat(),
    })


@resume_bp.delete("")
@token_required
def delete_resume():
    user = g.current_user
    resume = Resume.query.filter_by(user_id=user.id).order_by(Resume.uploaded_at.desc()).first()
    if not resume:
        return fail("No resume to delete", 404)
    if os.path.exists(resume.file_path):
        os.remove(resume.file_path)
    db.session.delete(resume)
    db.session.commit()
    return ok(None, "Resume deleted")
