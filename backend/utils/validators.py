import re

MOBILE_RE = re.compile(r"^[6-9]\d{9}$")  # Indian 10-digit mobile


def is_valid_mobile(mobile: str) -> bool:
    if not mobile:
        return False
    return bool(MOBILE_RE.match(mobile.strip()))


def allowed_file(filename: str, allowed_extensions: set) -> bool:
    return (
        "." in filename
        and filename.rsplit(".", 1)[1].lower() in allowed_extensions
    )
