def handler(event, context):
    # Lambda authorizer (TOKEN) de exemplo: libera qualquer token não vazio
    token = event.get("authorizationToken", "")
    effect = "Allow" if token else "Deny"
    return {
        "principalId": "user",
        "policyDocument": {
            "Version": "2012-10-17",
            "Statement": [
                {"Action": "execute-api:Invoke", "Effect": effect, "Resource": event["methodArn"]}
            ],
        },
    }
