"""Ledgerly API Flask application."""

import os

from flask import Flask, jsonify


def create_app() -> Flask:
    """Application factory, so tests and gunicorn build identical app instances."""
    app = Flask(__name__)

    @app.get("/health")
    def health():
        # The load balancer, the container HEALTHCHECK and the CI smoke test all call this.
        # Returning the version lets anyone trace a running container back to its Git tag.
        return jsonify(status="ok", version=os.environ.get("APP_VERSION", "dev"))

    from app.invoices import bp as invoices_bp

    app.register_blueprint(invoices_bp)
    return app
