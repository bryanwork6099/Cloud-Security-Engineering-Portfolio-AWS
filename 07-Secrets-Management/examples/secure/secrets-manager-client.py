"""
SECURE EXAMPLE

Retrieve application credentials from AWS Secrets Manager.

Security design:
- Uses the AWS SDK credential provider chain.
- Does not embed AWS access keys.
- Retrieves only the designated Project 07 secret.
- Does not print or log secret values.
- Uses a short-lived in-memory cache.
"""

import json
import logging
import os
import time
from typing import Any

import boto3
from botocore.exceptions import BotoCoreError, ClientError


logger = logging.getLogger(__name__)
logging.basicConfig(level=logging.INFO)

AWS_REGION = os.getenv("AWS_REGION", "ap-southeast-1")
SECRET_NAME = "project07/app/database/credentials"
CACHE_TTL_SECONDS = 300

_cached_secret: dict[str, Any] | None = None
_cache_expiry = 0.0


def get_secrets_manager_client():
    """
    Create a Secrets Manager client using the standard AWS
    credential provider chain.

    In AWS Lambda or EC2, use the attached IAM role.
    For local development, use an approved AWS CLI profile
    or another authorized credential provider.
    """
    session = boto3.Session(region_name=AWS_REGION)
    return session.client("secretsmanager")


def get_application_secret(force_refresh: bool = False) -> dict[str, Any]:
    """
    Retrieve and cache the Project 07 application secret.

    Secret values remain in memory and are never logged.
    """
    global _cached_secret, _cache_expiry

    current_time = time.monotonic()

    if (
        not force_refresh
        and _cached_secret is not None
        and current_time < _cache_expiry
    ):
        return _cached_secret.copy()

    client = get_secrets_manager_client()

    try:
        response = client.get_secret_value(
            SecretId=SECRET_NAME
        )

        secret_string = response.get("SecretString")

        if not secret_string:
            raise ValueError("SecretString is missing or empty.")

        secret_data = json.loads(secret_string)

        if not isinstance(secret_data, dict):
            raise ValueError("Secret must contain a JSON object.")

        required_fields = {"username", "password"}

        if not required_fields.issubset(secret_data):
            raise ValueError("Secret is missing required fields.")

        if not all(
            isinstance(secret_data[field], str)
            and secret_data[field]
            for field in required_fields
        ):
            raise ValueError("Secret contains invalid credential fields.")

        _cached_secret = secret_data
        _cache_expiry = current_time + CACHE_TTL_SECONDS

        logger.info("Application secret retrieved successfully.")

        return secret_data.copy()

    except (BotoCoreError, ClientError):
        logger.error("Unable to retrieve application secret.")
        raise

    except (json.JSONDecodeError, ValueError):
        logger.error("Application secret has an invalid structure.")
        raise


def clear_secret_cache() -> None:
    """Clear the in-memory secret cache."""
    global _cached_secret, _cache_expiry

    _cached_secret = None
    _cache_expiry = 0.0


def main() -> None:
    """
    Demonstrate secure retrieval without displaying credentials.

    The synthetic backend can be integrated separately.
    """
    try:
        secret = get_application_secret()

        # Demonstrate that the required fields are available
        # without exposing their values.
        logger.info(
            "Application credentials are available: %s",
            all(key in secret for key in ("username", "password")),
        )

    except (BotoCoreError, ClientError, ValueError):
        logger.error("Application credential initialization failed.")
        raise SystemExit(1)

    finally:
        clear_secret_cache()


if __name__ == "__main__":
    main()
