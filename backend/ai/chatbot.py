"""
SkillMatch AI — Chatbot Service
----------------------------------
Development-mode implementation: intent matching over Tamil/English
keywords with templated, context-aware responses (skills, resume,
interview prep, applications). In production, swap the `_generate`
body to call an external LLM using AI_API_KEY (kept server-side only,
never exposed to Flutter) while keeping this same function signature.
"""

_INTENTS_EN = [
    (["resume", "cv"], "Upload your resume from the Resume section — I will extract your skills, education, "
                        "and experience automatically to improve your job matches."),
    (["interview"], "For interviews: research the company, review the job's required skills against your own, "
                     "prepare 2-3 questions to ask, and practice explaining your experience with specific examples."),
    (["skill", "skills"], "Add your skills in Profile > Skills. The more accurate your skill list, the better your "
                           "AI match scores will be on the Recommendations tab."),
    (["apply", "application"], "You can apply directly from any Job Details screen. Track status (Applied, "
                                "Shortlisted, Interview, Selected) under the Applications tab."),
    (["salary"], "Set your preferred salary range in Profile so recommended jobs are filtered to match your "
                 "expectations."),
    (["safe", "safety"], "In Safety Preferences you can prioritize verified employers and set your maximum "
                          "travel distance — recommended jobs will respect those settings."),
    (["hello", "hi", "vanakkam"], "Hello! I'm the SkillMatch AI assistant. Ask me about jobs, resumes, skills, "
                                   "interviews, or applications."),
]

_INTENTS_TA = [
    (["resume", "ரெஸ்யூம்"], "உங்கள் ரெஸ்யூமை Resume பிரிவில் பதிவேற்றவும் — உங்கள் திறமைகள், கல்வி, அனுபவம் "
                              "தானாக எடுக்கப்படும்."),
    (["வேலை", "job"], "Jobs பிரிவில் தேடி, விரும்பும் வேலையை விண்ணப்பிக்கலாம்."),
    (["வணக்கம்", "hi", "hello"], "வணக்கம்! நான் SkillMatch AI உதவியாளர். வேலை, ரெஸ்யூம், திறமைகள் பற்றி கேளுங்கள்."),
]

_FALLBACK_EN = ("I can help with job search, resume tips, skills, interview preparation, and your applications. "
                "Could you tell me a bit more about what you need?")
_FALLBACK_TA = "வேலை தேடல், ரெஸ்யூம், திறமைகள் குறித்து நான் உதவ முடியும். மேலும் விவரம் சொல்ல முடியுமா?"


def _match(message: str, intents: list):
    msg = message.lower()
    for keywords, response in intents:
        if any(kw.lower() in msg for kw in keywords):
            return response
    return None


def generate_reply(message: str, language: str = "en") -> str:
    if not message or not message.strip():
        return _FALLBACK_TA if language == "ta" else _FALLBACK_EN

    if language == "ta":
        reply = _match(message, _INTENTS_TA) or _match(message, _INTENTS_EN)
        return reply or _FALLBACK_TA

    reply = _match(message, _INTENTS_EN)
    return reply or _FALLBACK_EN
