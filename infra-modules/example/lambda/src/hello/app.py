import json
import os


def handler(event, context):
    print(f"[{os.environ.get('LOG_LEVEL')}] evento: {json.dumps(event)}")
    return {"statusCode": 200, "body": "hello"}
