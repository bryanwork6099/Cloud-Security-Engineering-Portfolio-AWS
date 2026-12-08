"""
INSECURE EXAMPLE — FOR SECURITY TRAINING ONLY

Demonstrates hardcoded AWS-style credentials.
Never use this pattern in a real application.

The values below are synthetic placeholders.
"""

import boto3
from botocore.exceptions import BotoCoreError, ClientError

# Intentionally insecure: credentials embedded in source code.
AWS_ACCESS_KEY_ID = "EXAMPLEACCESSKEY123456"
AWS_SECRET_ACCESS_KEY = "EXAMPLESECRETKEY_DO_NOT_USE_123456789"
AWS_REGION = "ap-southeast-1"


def create_insecure_session():
    """Create a session using hardcoded placeholder credentials."""
    return boto3.Session(
        aws_access_key_id=AWS_ACCESS_KEY_ID,
        aws_secret_access_key=AWS_SECRET_ACCESS_KEY,
        region_name=AWS_REGION,
    )


def demonstrate_insecure_access():
    """Demonstrate the insecure credential-handling pattern."""
    try:
        session = create_insecure_session()
        sts = session.client("sts")

        # This call is expected to fail because the credentials are fake.
        sts.get_caller_identity()

    except (BotoCoreError, ClientError):
        # Do not print credential values or exception details.
        print("Authentication failed: demonstration credentials are invalid.")


if __name__ == "__main__":
    demonstrate_insecure_access()
