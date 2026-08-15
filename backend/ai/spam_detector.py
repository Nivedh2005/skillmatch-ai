"""
SkillMatch AI — Fake/Spam Job Detector
----------------------------------------
Combines a TF-IDF + Logistic Regression text classifier (trained at
startup on a small labeled bootstrap dataset — swap in real historical
data in production) with explicit rule-based red flags (unrealistic
salary, payment requests, requests for sensitive info). Produces a
risk_score (0-100), a classification, and human-readable reasons.
"""
import re
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression

# --- Small bootstrap training set (development). Replace/extend with
# real historical genuine vs fraudulent job postings in production. ---
_TRAIN_TEXTS = [
    "Software developer needed, competitive salary, apply with resume, interview process, office location provided",
    "Data entry assistant, part time, fixed monthly salary, standard onboarding, ID proof required for HR records",
    "Customer support executive, Tamil and English, shift based, EPF and ESI provided, walk-in interview",
    "Registered nurse required, hospital shift duty, verified employer, salary as per experience",
    "Earn 5000 per day work from home no experience no interview pay registration fee to start immediately",
    "Urgent hiring pay Rs 2000 security deposit to confirm your job send your bank OTP and Aadhaar number now",
    "Guaranteed job 100% selection just pay processing fee via UPI no interview needed limited seats",
    "Work from home data entry earn lakhs per month no skills required pay small fee for training kit",
    "Immediate joining send your bank account password and OTP to activate your employee salary account",
    "High salary abroad job visa guaranteed pay agent fee first no company details provided",
]
_TRAIN_LABELS = [0, 0, 0, 0, 1, 1, 1, 1, 1, 1]  # 0 = genuine, 1 = suspicious

_vectorizer = TfidfVectorizer(stop_words="english")
_X_train = _vectorizer.fit_transform(_TRAIN_TEXTS)
_model = LogisticRegression(max_iter=1000)
_model.fit(_X_train, _TRAIN_LABELS)

_SENSITIVE_INFO_PATTERNS = [
    r"\botp\b", r"bank\s+password", r"\bcvv\b", r"aadhaar", r"account\s+password",
    r"pin\s+number", r"credit\s+card\s+number",
]
_PAYMENT_REQUEST_PATTERNS = [
    r"registration\s+fee", r"processing\s+fee", r"security\s+deposit",
    r"pay\s+(rs|inr|\$|₹)", r"training\s+kit", r"agent\s+fee",
    r"pay.*(to confirm|to start|to activate)",
]
_UNREALISTIC_PHRASES = [
    r"100%\s*selection", r"guaranteed\s+job", r"no\s+interview", r"earn\s+lakhs",
    r"work\s+from\s+home.*no\s+experience.*no\s+interview",
]


def _rule_based_flags(text: str):
    text_l = text.lower()
    reasons = []
    score = 0

    for pat in _SENSITIVE_INFO_PATTERNS:
        if re.search(pat, text_l):
            reasons.append("Requests sensitive personal/banking information")
            score += 30
            break

    for pat in _PAYMENT_REQUEST_PATTERNS:
        if re.search(pat, text_l):
            reasons.append("Asks the candidate to pay money upfront")
            score += 30
            break

    for pat in _UNREALISTIC_PHRASES:
        if re.search(pat, text_l):
            reasons.append("Contains unrealistic hiring claims (e.g. guaranteed job, no interview)")
            score += 20
            break

    return score, reasons


def _salary_flag(salary_min, salary_max, category_avg_max=None):
    reasons = []
    score = 0
    if salary_min and salary_max and salary_max > 0:
        if salary_min > salary_max:
            reasons.append("Minimum salary is higher than maximum salary")
            score += 15
        if category_avg_max and salary_max > category_avg_max * 3:
            reasons.append("Salary is unusually high compared to similar roles")
            score += 20
    return score, reasons


def analyze_job(title: str, description: str, required_skills: str,
                 salary_min=None, salary_max=None, category_avg_max=None) -> dict:
    combined_text = " ".join(filter(None, [title, description, required_skills]))

    # ML classifier probability
    vec = _vectorizer.transform([combined_text])
    proba_suspicious = float(_model.predict_proba(vec)[0][1]) * 100

    # Rule-based signals
    rule_score, rule_reasons = _rule_based_flags(combined_text)
    salary_score, salary_reasons = _salary_flag(salary_min, salary_max, category_avg_max)

    reasons = rule_reasons + salary_reasons
    risk_score = min(100.0, round((proba_suspicious * 0.5) + rule_score + salary_score, 2))

    if risk_score >= 60:
        classification = "suspicious"
    elif risk_score >= 30:
        classification = "requires_review"
    else:
        classification = "genuine"

    if not reasons and classification != "genuine":
        reasons.append("Text pattern statistically similar to known suspicious postings")

    return {
        "risk_score": risk_score,
        "classification": classification,
        "reasons": reasons,
    }
