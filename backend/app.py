import logging
from flask import Flask
from sqlalchemy import text
from sqlalchemy.exc import OperationalError

from config import Config
from extensions import db, cors
from utils.responses import ok, fail


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    logging.basicConfig(level=logging.INFO)

    db.init_app(app)
    cors.init_app(app, resources={r"/api/*": {"origins": app.config["CORS_ORIGINS"]}})

    # Import models so SQLAlchemy is aware of them (needed for create_all / migrations)
    with app.app_context():
        import models  # noqa: F401

    # --- Register blueprints ---
    from routes.auth_routes import auth_bp
    from routes.profile_routes import profile_bp
    from routes.resume_routes import resume_bp
    from routes.job_routes import jobs_bp
    from routes.recommendation_routes import recommendations_bp
    from routes.application_routes import applications_bp
    from routes.safety_routes import safety_bp
    from routes.chatbot_routes import chatbot_bp, notifications_bp
    from routes.employer_routes import employer_bp
    from routes.admin_routes import admin_bp

    app.register_blueprint(auth_bp)
    app.register_blueprint(profile_bp)
    app.register_blueprint(resume_bp)
    app.register_blueprint(jobs_bp)
    app.register_blueprint(recommendations_bp)
    app.register_blueprint(applications_bp)
    app.register_blueprint(safety_bp)
    app.register_blueprint(chatbot_bp)
    app.register_blueprint(notifications_bp)
    app.register_blueprint(employer_bp)
    app.register_blueprint(admin_bp)

    # --- Health check ---
    @app.get("/api/health")
    def health():
        db_status = "connected"
        try:
            db.session.execute(text("SELECT 1"))
        except OperationalError:
            db_status = "disconnected"
            return fail("SkillMatch AI backend is running, but the database is unreachable. "
                        "Check MySQL is running and backend/.env is configured correctly.", 503,
                        errors={"database": db_status})
        return ok({"database": db_status}, "SkillMatch AI backend is running")

    # --- Error handlers ---
    @app.errorhandler(404)
    def not_found(_e):
        return fail("The requested resource was not found", 404)

    @app.errorhandler(405)
    def method_not_allowed(_e):
        return fail("Method not allowed on this endpoint", 405)

    @app.errorhandler(413)
    def too_large(_e):
        return fail("Uploaded file is too large", 413)

    @app.errorhandler(500)
    def server_error(_e):
        app.logger.exception("Unhandled server error")
        return fail("An unexpected error occurred. Please try again.", 500)

    return app


app = create_app()

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=app.config["DEBUG"])
