import boto3 # type: ignore

import json

s3 = boto3.client('s3')

def lambda_handler(event, context):

  image_name = event["queryStringParameters"]["image_name"]

  url = s3.generate_presigned_url(
    "get_object",
    Params={
      "Bucket":"my-image-storage-jeevan",
      "Key":image_name
    },
    ExpiresIn=3600
  )

  return {
    "statusCode":200,
    "body":json.dumps({
      "image_url":url
    })
  }