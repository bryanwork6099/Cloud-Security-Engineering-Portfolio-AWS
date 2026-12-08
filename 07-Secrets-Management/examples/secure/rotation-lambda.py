"""
AWS Secrets Manager four-step rotation Lambda.

Rotation stages:
1. createSecret
2. setSecret
3. testSecret
4. finishSecret

The DynamoDB table is a synthetic credential backend.
It does not represent production database authentication.

Security:
- Exact secret ARN allowlisting.
- No hardcoded credentials.
- No plaintext passwords in DynamoDB.
- SHA-256 digest of a high-entropy synthetic password.
- No secret values in logs.
- Idempotent rotation operations.
- Resource-scoped IAM permissions.
"""

import hashlib
import hmac
import json
import logging
import os
import secrets
import string

import boto3
from botocore.exceptions import ClientError


logger = logging.getLogger()
logger.setLevel(logging.INFO)

REGION = os.environ.get("AWS_REGION", "ap-southeast-1")
BACKEND_TABLE = os.environ["BACKEND_TABLE"]
EXPECTED_SECRET_ARN = os.environ["SECRET_ARN"]

CREDENTIAL_ID = "project07-application"
PASSWORD_LENGTH = 32

secrets_manager = boto3.client(
    "secretsmanager",
    region_name=REGION,
)

dynamodb = boto3.resource(
    "dynamodb",
    region_name=REGION,
)

backend_table = dynamodb.Table(BACKEND_TABLE)


def generate_password(length: int = PASSWORD_LENGTH) -> str:
    """Generate a high-entropy synthetic application password."""
    alphabet = (
        string.ascii_letters
        + string.digits
        + "!@#$%^&*()-_=+"
    )

    return "".join(
        secrets.choice(alphabet)
        for _ in range(length)
    )


def password_digest(password: str) -> str:
    """Return the SHA-256 digest of a synthetic password."""
    return hashlib.sha256(
        password.encode("utf-8")
    ).hexdigest()


def validate_secret_id(secret_id: str) -> None:
    """Allow access only to the configured Project 07 secret."""
    if secret_id != EXPECTED_SECRET_ARN:
        raise ValueError("Secret ARN is not authorized.")


def get_secret_metadata(secret_id: str) -> dict:
    """Retrieve metadata without exposing secret contents."""
    validate_secret_id(secret_id)

    metadata = secrets_manager.describe_secret(
        SecretId=secret_id
    )

    if metadata.get("ARN") != EXPECTED_SECRET_ARN:
        raise ValueError("Secret ARN validation failed.")

    if metadata.get("RotationEnabled") is not True:
        raise ValueError("Rotation is not enabled.")

    return metadata


def get_version(secret_id: str, version_id: str) -> dict:
    """Retrieve and validate a specific secret version."""
    validate_secret_id(secret_id)

    response = secrets_manager.get_secret_value(
        SecretId=secret_id,
        VersionId=version_id,
    )

    value = response.get("SecretString")

    if not value:
        raise ValueError("SecretString is missing.")

    try:
        data = json.loads(value)
    except (TypeError, json.JSONDecodeError):
        raise ValueError("Secret JSON is invalid.") from None

    if not isinstance(data, dict):
        raise ValueError("Secret must be a JSON object.")

    if not all(
        isinstance(data.get(field), str) and data[field]
        for field in ("username", "password")
    ):
        raise ValueError("Secret credential structure is invalid.")

    return data


def put_version(
    secret_id: str,
    token: str,
    value: dict,
) -> None:
    """Create an AWSPENDING version."""
    validate_secret_id(secret_id)

    secrets_manager.put_secret_value(
        SecretId=secret_id,
        ClientRequestToken=token,
        SecretString=json.dumps(value),
        VersionStages=["AWSPENDING"],
    )

def create_secret(secret_id: str, token: str) -> None:
    """Create a new pending synthetic credential."""
    metadata = get_secret_metadata(secret_id)
    versions = metadata.get("VersionIdsToStages", {})

    if "AWSCURRENT" in versions.get(token, []):
        raise ValueError("Rotation token is already current.")

    # Check whether the pending VALUE exists, not just its stage.
    # Secrets Manager may assign AWSPENDING before the value is written.
    try:
        get_version(secret_id, token)
    except ClientError as error:
        error_code = error.response.get("Error", {}).get("Code")

        if error_code != "ResourceNotFoundException":
            raise
    else:
        logger.info("Pending secret value already exists.")
        return

    current_version_id = next(
        (
            version_id
            for version_id, stages in versions.items()
            if "AWSCURRENT" in stages
        ),
        None,
    )

    if not current_version_id:
        raise ValueError("Current secret version was not found.")

    current = get_version(
        secret_id,
        current_version_id,
    )

    pending = {
        "username": current["username"],
        "password": generate_password(),
    }

    put_version(
        secret_id,
        token,
        pending,
    )

    logger.info("Pending secret version created.")

def set_secret(secret_id: str, token: str) -> None:
    """
    Update the synthetic backend.

    Only the password digest is stored in DynamoDB.
    This is a simulation, not a production database password change.
    """
    metadata = get_secret_metadata(secret_id)
    versions = metadata.get("VersionIdsToStages", {})

    if "AWSPENDING" not in versions.get(token, []):
        if "AWSCURRENT" in versions.get(token, []):
            logger.info("Version is already current.")
            return

        raise ValueError("Pending version was not found.")

    pending = get_version(secret_id, token)

    current_version_id = next(
        (
            version_id
            for version_id, stages in versions.items()
            if "AWSCURRENT" in stages
        ),
        None,
    )

    if not current_version_id:
        raise ValueError("Current secret version was not found.")

    current = get_version(
        secret_id,
        current_version_id,
    )

    if pending["username"] != current["username"]:
        raise ValueError("Username change is not permitted.")

    backend_table.put_item(
        Item={
            "credential_id": CREDENTIAL_ID,
            "username": pending["username"],
            "password_sha256": password_digest(
                pending["password"]
            ),
        }
    )

    logger.info("Synthetic backend credential updated.")


def test_secret(secret_id: str, token: str) -> None:
    """Validate the pending password digest against the backend."""
    metadata = get_secret_metadata(secret_id)
    versions = metadata.get("VersionIdsToStages", {})

    if "AWSPENDING" not in versions.get(token, []):
        raise ValueError("Pending version was not found.")

    pending = get_version(secret_id, token)

    response = backend_table.get_item(
        Key={
            "credential_id": CREDENTIAL_ID,
        },
        ConsistentRead=True,
    )

    backend_credential = response.get("Item")

    if not backend_credential:
        raise ValueError("Synthetic backend credential was not found.")

    expected_digest = password_digest(
        pending["password"]
    )

    stored_digest = backend_credential.get(
        "password_sha256",
        "",
    )

    username_matches = (
        backend_credential.get("username")
        == pending["username"]
    )

    digest_matches = (
        isinstance(stored_digest, str)
        and hmac.compare_digest(
            stored_digest,
            expected_digest,
        )
    )

    if not username_matches or not digest_matches:
        raise ValueError("Synthetic backend validation failed.")

    logger.info("Pending credential validation succeeded.")

def finish_secret(secret_id: str, token: str) -> None:
    """Promote the validated pending version and remove AWSPENDING."""
    metadata = get_secret_metadata(secret_id)
    versions = metadata.get("VersionIdsToStages", {})
    token_stages = versions.get(token, [])

    # Promote only if this version is not already current.
    if "AWSCURRENT" not in token_stages:
        if "AWSPENDING" not in token_stages:
            raise ValueError("Pending version was not found.")

        current_version_id = next(
            (
                version_id
                for version_id, stages in versions.items()
                if "AWSCURRENT" in stages
            ),
            None,
        )

        if not current_version_id:
            raise ValueError("Current version was not found.")

        # Validate the pending credential before promotion.
        test_secret(secret_id, token)

        secrets_manager.update_secret_version_stage(
            SecretId=secret_id,
            VersionStage="AWSCURRENT",
            MoveToVersionId=token,
            RemoveFromVersionId=current_version_id,
        )

        logger.info("Validated secret version promoted.")
    else:
        logger.info("Version is already current.")

    # Remove AWSPENDING even when the version was already promoted.
    if "AWSPENDING" in token_stages:
        secrets_manager.update_secret_version_stage(
            SecretId=secret_id,
            VersionStage="AWSPENDING",
            RemoveFromVersionId=token,
        )

        logger.info("Pending version label removed.")

def lambda_handler(event, context):
    """Process a Secrets Manager rotation request."""
    if not isinstance(event, dict):
        raise ValueError("Invalid rotation event.")

    secret_id = event.get("SecretId")
    token = event.get("ClientRequestToken")
    step = event.get("Step")

    if not all(
        isinstance(value, str) and value
        for value in (secret_id, token, step)
    ):
        raise ValueError("Rotation event is missing required fields.")

    validate_secret_id(secret_id)

    handlers = {
        "createSecret": create_secret,
        "setSecret": set_secret,
        "testSecret": test_secret,
        "finishSecret": finish_secret,
    }

    handler = handlers.get(step)

    if handler is None:
        raise ValueError("Unsupported rotation step.")

    try:
        metadata = get_secret_metadata(secret_id)
        versions = metadata.get("VersionIdsToStages", {})
        token_stages = versions.get(token, [])

        if step == "createSecret":
            if "AWSCURRENT" in token_stages:
                raise ValueError("Rotation token is already current.")

        elif "AWSPENDING" not in token_stages:
            if step == "finishSecret" and "AWSCURRENT" in token_stages:
                logger.info("Rotation already completed.")
                return {"status": "already-completed"}

            raise ValueError("Rotation token has no pending version.")

        handler(secret_id, token)

        return {
            "status": "success",
            "step": step,
        }

    except ClientError:
        logger.error(
            "AWS service operation failed during rotation step: %s",
            step,
        )
        raise

    except ValueError:
        logger.error(
            "Rotation validation failed at step: %s",
            step,
        )
        raise
