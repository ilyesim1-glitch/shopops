"""CloudWatch alarm -> SNS -> Lambda: log the incident in DynamoDB and archive JSON in S3."""
import json
import os
import uuid
from datetime import datetime, timezone

import boto3

dynamodb = boto3.resource("dynamodb")
s3 = boto3.client("s3")
TABLE = os.environ["TABLE_NAME"]
BUCKET = os.environ["BUCKET"]


def lambda_handler(event, context):
    results = []
    for record in event.get("Records", []):
        raw = record["Sns"]["Message"]
        try:
            alarm = json.loads(raw)
        except json.JSONDecodeError:
            alarm = {"AlarmName": "unknown", "NewStateReason": raw}

        now = datetime.now(timezone.utc)
        incident = {
            "id": str(uuid.uuid4()),
            "alarm_name": alarm.get("AlarmName", "unknown"),
            "state": alarm.get("NewStateValue", "UNKNOWN"),
            "reason": alarm.get("NewStateReason", ""),
            "region": alarm.get("Region", ""),
            "detected_at": alarm.get("StateChangeTime", now.isoformat()),
            "processed_at": now.isoformat(),
        }

        dynamodb.Table(TABLE).put_item(Item=incident)

        key = f"incidents/{now:%Y/%m/%d}/{incident['id']}.json"
        s3.put_object(
            Bucket=BUCKET,
            Key=key,
            Body=json.dumps({"incident": incident, "raw_alarm": alarm}, indent=2).encode(),
            ContentType="application/json",
        )
        results.append({"id": incident["id"], "s3_key": key})

    return {"statusCode": 200, "body": json.dumps(results)}
