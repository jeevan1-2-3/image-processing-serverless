import json
import boto3 # type: ignore
import time

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('Images')

def lambda_handler(event, context):

    # Dummy sample data
    # Replace later with Shopprop API

    images = [
        {
           "image_name": f"test-{int(time.time())}.jpg",
           "image_url":"https://i.pinimg.com/736x/9c/0d/ac/9c0dac5c0ec22df48e2f352464d1bc20.jpg"
        }
    ]

    for item in images:

        table.put_item(
            Item={
                "image_name": item["image_name"],
                "image_url": item["image_url"]
            }
        )

    return {
      "statusCode":200,
      "body":"Inserted into DynamoDB"
    }