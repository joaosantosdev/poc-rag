import os


def handler(event, context):
    # Recebe {"bucket": ..., "key": ...} da Step Function
    print(f"Ingerindo s3://{event['bucket']}/{event['key']} (bucket configurado: {os.environ.get('BUCKET_NAME')})")
    return {"status": "ok", "key": event["key"]}
