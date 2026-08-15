from flask import Blueprint, request, g

from extensions import db
from models import ChatSession, ChatMessage, Notification
from utils.responses import ok, fail
from middleware.auth import token_required
from ai.chatbot import generate_reply

chatbot_bp = Blueprint("chatbot", __name__, url_prefix="/api/chatbot")
notifications_bp = Blueprint("notifications", __name__, url_prefix="/api/notifications")


def _get_or_create_session(user_id):
    session = ChatSession.query.filter_by(user_id=user_id).order_by(ChatSession.started_at.desc()).first()
    if not session:
        session = ChatSession(user_id=user_id)
        db.session.add(session)
        db.session.commit()
    return session


@chatbot_bp.post("/message")
@token_required
def send_message():
    user = g.current_user
    body = request.get_json(silent=True) or {}
    message = (body.get("message") or "").strip()
    language = body.get("language", user.preferred_language or "en")

    if not message:
        return fail("message is required", 422)

    session = _get_or_create_session(user.id)
    db.session.add(ChatMessage(session_id=session.id, sender="user", message=message))

    reply = generate_reply(message, language)
    db.session.add(ChatMessage(session_id=session.id, sender="bot", message=reply))
    db.session.commit()

    return ok({"reply": reply, "session_id": session.id})


@chatbot_bp.get("/history")
@token_required
def chat_history():
    user = g.current_user
    session = ChatSession.query.filter_by(user_id=user.id).order_by(ChatSession.started_at.desc()).first()
    if not session:
        return ok({"messages": []})
    messages = ChatMessage.query.filter_by(session_id=session.id).order_by(ChatMessage.created_at.asc()).all()
    return ok({"messages": [
        {"sender": m.sender, "message": m.message, "created_at": m.created_at.isoformat()} for m in messages
    ]})


@notifications_bp.get("")
@token_required
def list_notifications():
    user = g.current_user
    notifs = Notification.query.filter_by(user_id=user.id).order_by(Notification.created_at.desc()).all()
    return ok({"notifications": [
        {"id": n.id, "title": n.title, "body": n.body, "type": n.type,
         "is_read": n.is_read, "created_at": n.created_at.isoformat()}
        for n in notifs
    ]})


@notifications_bp.put("/<int:notification_id>/read")
@token_required
def mark_read(notification_id):
    user = g.current_user
    notif = Notification.query.filter_by(id=notification_id, user_id=user.id).first()
    if not notif:
        return fail("Notification not found", 404)
    notif.is_read = True
    db.session.commit()
    return ok(None, "Notification marked as read")
