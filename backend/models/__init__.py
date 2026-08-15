from extensions import db
from datetime import datetime


class Role(db.Model):
    __tablename__ = "roles"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(30), unique=True, nullable=False)


class User(db.Model):
    __tablename__ = "users"
    id = db.Column(db.BigInteger, primary_key=True)
    mobile_number = db.Column(db.String(15), unique=True, nullable=False)
    email = db.Column(db.String(120), unique=True)
    full_name = db.Column(db.String(120))
    gender = db.Column(db.String(30), default="prefer_not_to_say")
    preferred_language = db.Column(db.String(5), default="en")
    is_active = db.Column(db.Boolean, default=True)
    is_verified = db.Column(db.Boolean, default=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    roles = db.relationship("Role", secondary="user_roles", backref="users")
    profile = db.relationship("UserProfile", backref="user", uselist=False, cascade="all, delete-orphan")

    def role_names(self):
        return [r.name for r in self.roles]

    def to_dict(self):
        return {
            "id": self.id,
            "mobile_number": self.mobile_number,
            "email": self.email,
            "full_name": self.full_name,
            "gender": self.gender,
            "preferred_language": self.preferred_language,
            "is_verified": self.is_verified,
            "roles": self.role_names(),
        }


class UserRole(db.Model):
    __tablename__ = "user_roles"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    role_id = db.Column(db.Integer, db.ForeignKey("roles.id", ondelete="CASCADE"), nullable=False)


class OtpVerification(db.Model):
    __tablename__ = "otp_verifications"
    id = db.Column(db.BigInteger, primary_key=True)
    mobile_number = db.Column(db.String(15), nullable=False, index=True)
    otp_hash = db.Column(db.String(255), nullable=False)
    purpose = db.Column(db.String(20), default="login")
    attempts = db.Column(db.Integer, default=0)
    max_attempts = db.Column(db.Integer, default=5)
    is_used = db.Column(db.Boolean, default=False)
    expires_at = db.Column(db.DateTime, nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)


class RefreshToken(db.Model):
    __tablename__ = "refresh_tokens"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    token_hash = db.Column(db.String(255), nullable=False)
    is_revoked = db.Column(db.Boolean, default=False)
    expires_at = db.Column(db.DateTime, nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)


class UserProfile(db.Model):
    __tablename__ = "user_profiles"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False)
    location_text = db.Column(db.String(255))
    latitude = db.Column(db.Numeric(10, 7))
    longitude = db.Column(db.Numeric(10, 7))
    preferred_category = db.Column(db.String(100))
    preferred_salary_min = db.Column(db.Integer)
    preferred_salary_max = db.Column(db.Integer)
    preferred_distance_km = db.Column(db.Integer, default=25)
    employment_type = db.Column(db.String(20), default="full_time")
    work_mode = db.Column(db.String(20), default="onsite")
    languages = db.Column(db.String(255))
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def to_dict(self):
        return {
            "location_text": self.location_text,
            "latitude": float(self.latitude) if self.latitude is not None else None,
            "longitude": float(self.longitude) if self.longitude is not None else None,
            "preferred_category": self.preferred_category,
            "preferred_salary_min": self.preferred_salary_min,
            "preferred_salary_max": self.preferred_salary_max,
            "preferred_distance_km": self.preferred_distance_km,
            "employment_type": self.employment_type,
            "work_mode": self.work_mode,
            "languages": self.languages,
        }


class Skill(db.Model):
    __tablename__ = "skills"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), unique=True, nullable=False)


class UserSkill(db.Model):
    __tablename__ = "user_skills"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    skill_id = db.Column(db.Integer, db.ForeignKey("skills.id", ondelete="CASCADE"), nullable=False)
    proficiency = db.Column(db.String(20), default="intermediate")

    skill = db.relationship("Skill")


class Education(db.Model):
    __tablename__ = "education"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    degree = db.Column(db.String(150))
    institution = db.Column(db.String(150))
    field_of_study = db.Column(db.String(150))
    start_year = db.Column(db.Integer)
    end_year = db.Column(db.Integer)


class Experience(db.Model):
    __tablename__ = "experience"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    job_title = db.Column(db.String(150))
    company_name = db.Column(db.String(150))
    start_date = db.Column(db.Date)
    end_date = db.Column(db.Date)
    is_current = db.Column(db.Boolean, default=False)
    description = db.Column(db.Text)


class Company(db.Model):
    __tablename__ = "companies"
    id = db.Column(db.BigInteger, primary_key=True)
    name = db.Column(db.String(150), nullable=False)
    website = db.Column(db.String(255))
    description = db.Column(db.Text)
    logo_path = db.Column(db.String(255))
    created_at = db.Column(db.DateTime, default=datetime.utcnow)


class Employer(db.Model):
    __tablename__ = "employers"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False)
    company_id = db.Column(db.BigInteger, db.ForeignKey("companies.id", ondelete="SET NULL"))
    designation = db.Column(db.String(120))
    verification_status = db.Column(db.String(20), default="pending")
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    company = db.relationship("Company")


class JobCategory(db.Model):
    __tablename__ = "job_categories"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), unique=True, nullable=False)


class Job(db.Model):
    __tablename__ = "jobs"
    id = db.Column(db.BigInteger, primary_key=True)
    employer_id = db.Column(db.BigInteger, db.ForeignKey("employers.id", ondelete="CASCADE"), nullable=False)
    company_id = db.Column(db.BigInteger, db.ForeignKey("companies.id", ondelete="SET NULL"))
    category_id = db.Column(db.Integer, db.ForeignKey("job_categories.id", ondelete="SET NULL"))
    title = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text, nullable=False)
    required_skills = db.Column(db.Text)
    required_education = db.Column(db.String(255))
    required_experience_years = db.Column(db.Numeric(3, 1), default=0)
    salary_min = db.Column(db.Integer)
    salary_max = db.Column(db.Integer)
    employment_type = db.Column(db.String(20), default="full_time")
    work_mode = db.Column(db.String(20), default="onsite")
    location_text = db.Column(db.String(255))
    latitude = db.Column(db.Numeric(10, 7))
    longitude = db.Column(db.Numeric(10, 7))
    status = db.Column(db.String(20), default="active")
    review_status = db.Column(db.String(20), default="genuine")
    risk_score = db.Column(db.Numeric(5, 2), default=0)
    closing_date = db.Column(db.Date)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    company = db.relationship("Company")
    employer = db.relationship("Employer")

    def to_dict(self, match_score=None):
        d = {
            "id": self.id,
            "title": self.title,
            "description": self.description,
            "required_skills": self.required_skills,
            "required_education": self.required_education,
            "required_experience_years": float(self.required_experience_years or 0),
            "salary_min": self.salary_min,
            "salary_max": self.salary_max,
            "employment_type": self.employment_type,
            "work_mode": self.work_mode,
            "location_text": self.location_text,
            "latitude": float(self.latitude) if self.latitude is not None else None,
            "longitude": float(self.longitude) if self.longitude is not None else None,
            "status": self.status,
            "review_status": self.review_status,
            "closing_date": self.closing_date.isoformat() if self.closing_date else None,
            "company_name": self.company.name if self.company else None,
            "verified_employer": self.employer.verification_status == "verified" if self.employer else False,
        }
        if match_score is not None:
            d["match_score"] = match_score
        return d


class Application(db.Model):
    __tablename__ = "applications"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    job_id = db.Column(db.BigInteger, db.ForeignKey("jobs.id", ondelete="CASCADE"), nullable=False)
    resume_id = db.Column(db.BigInteger, db.ForeignKey("resumes.id", ondelete="SET NULL"))
    status = db.Column(db.String(20), default="applied")
    applied_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    job = db.relationship("Job")


class SavedJob(db.Model):
    __tablename__ = "saved_jobs"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    job_id = db.Column(db.BigInteger, db.ForeignKey("jobs.id", ondelete="CASCADE"), nullable=False)
    saved_at = db.Column(db.DateTime, default=datetime.utcnow)

    job = db.relationship("Job")


class Recommendation(db.Model):
    __tablename__ = "recommendations"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    job_id = db.Column(db.BigInteger, db.ForeignKey("jobs.id", ondelete="CASCADE"), nullable=False)
    match_score = db.Column(db.Numeric(5, 2), nullable=False)
    skills_score = db.Column(db.Numeric(5, 2), default=0)
    experience_score = db.Column(db.Numeric(5, 2), default=0)
    education_score = db.Column(db.Numeric(5, 2), default=0)
    location_score = db.Column(db.Numeric(5, 2), default=0)
    generated_at = db.Column(db.DateTime, default=datetime.utcnow)

    job = db.relationship("Job")


class Resume(db.Model):
    __tablename__ = "resumes"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    file_path = db.Column(db.String(255), nullable=False)
    original_filename = db.Column(db.String(255))
    extracted_text = db.Column(db.Text)
    extracted_skills = db.Column(db.Text)
    extracted_education = db.Column(db.Text)
    extracted_experience = db.Column(db.Text)
    uploaded_at = db.Column(db.DateTime, default=datetime.utcnow)


class SafetyPreference(db.Model):
    __tablename__ = "safety_preferences"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False)
    max_travel_distance_km = db.Column(db.Integer, default=15)
    verified_employers_only = db.Column(db.Boolean, default=True)
    preferred_work_area = db.Column(db.String(255))
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)


class Notification(db.Model):
    __tablename__ = "notifications"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    title = db.Column(db.String(200), nullable=False)
    body = db.Column(db.Text)
    type = db.Column(db.String(50), default="general")
    is_read = db.Column(db.Boolean, default=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)


class ChatSession(db.Model):
    __tablename__ = "chat_sessions"
    id = db.Column(db.BigInteger, primary_key=True)
    user_id = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    started_at = db.Column(db.DateTime, default=datetime.utcnow)


class ChatMessage(db.Model):
    __tablename__ = "chat_messages"
    id = db.Column(db.BigInteger, primary_key=True)
    session_id = db.Column(db.BigInteger, db.ForeignKey("chat_sessions.id", ondelete="CASCADE"), nullable=False)
    sender = db.Column(db.String(10), nullable=False)
    message = db.Column(db.Text, nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)


class FraudReport(db.Model):
    __tablename__ = "fraud_reports"
    id = db.Column(db.BigInteger, primary_key=True)
    job_id = db.Column(db.BigInteger, db.ForeignKey("jobs.id", ondelete="CASCADE"))
    reported_by = db.Column(db.BigInteger, db.ForeignKey("users.id", ondelete="SET NULL"))
    reason = db.Column(db.Text)
    status = db.Column(db.String(20), default="open")
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
