"""
SkillMatch AI — Resume Parser
-------------------------------
Extracts raw text from PDF/DOC/DOCX resumes and pulls out likely
skills, education, and experience mentions using keyword matching
against the known skills table plus lightweight regex heuristics.
This is intentionally simple and transparent (explainable), rather
than a black-box model, so matches can be shown to the user.
"""
import re
import io

from pypdf import PdfReader
import docx


def extract_text(file_bytes: bytes, filename: str) -> str:
    ext = filename.rsplit(".", 1)[-1].lower()
    if ext == "pdf":
        return _extract_pdf(file_bytes)
    if ext in ("doc", "docx"):
        return _extract_docx(file_bytes)
    raise ValueError(f"Unsupported resume file type: {ext}")


def _extract_pdf(file_bytes: bytes) -> str:
    reader = PdfReader(io.BytesIO(file_bytes))
    return "\n".join(page.extract_text() or "" for page in reader.pages)


def _extract_docx(file_bytes: bytes) -> str:
    document = docx.Document(io.BytesIO(file_bytes))
    return "\n".join(p.text for p in document.paragraphs)


_EDU_KEYWORDS = [
    "b.sc", "b.e", "b.tech", "bachelor", "m.sc", "m.tech", "master",
    "diploma", "12th", "10th", "phd", "mba", "bca", "mca",
]
_EXP_KEYWORDS = [
    "experience", "worked at", "employed", "internship", "years of experience",
]


def extract_skills(resume_text: str, known_skills: list) -> list:
    text_lower = resume_text.lower()
    found = []
    for skill in known_skills:
        pattern = r"\b" + re.escape(skill.lower()) + r"\b"
        if re.search(pattern, text_lower):
            found.append(skill)
    return found


def extract_education_lines(resume_text: str) -> list:
    lines = [l.strip() for l in resume_text.splitlines() if l.strip()]
    return [l for l in lines if any(kw in l.lower() for kw in _EDU_KEYWORDS)][:10]


def extract_experience_lines(resume_text: str) -> list:
    lines = [l.strip() for l in resume_text.splitlines() if l.strip()]
    return [l for l in lines if any(kw in l.lower() for kw in _EXP_KEYWORDS)][:10]


def parse_resume(file_bytes: bytes, filename: str, known_skills: list) -> dict:
    text = extract_text(file_bytes, filename)
    return {
        "text": text,
        "skills": extract_skills(text, known_skills),
        "education": extract_education_lines(text),
        "experience": extract_experience_lines(text),
    }
