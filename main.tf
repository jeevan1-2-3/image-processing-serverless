resource "aws_s3_bucket" "images" {
  bucket = "my-image-storage-jeevan-task2-2026"
}
resource "aws_dynamodb_table" "images" {

  name = "Images"

  hash_key = "image_name"

  billing_mode = "PAY_PER_REQUEST"

  stream_enabled = true

  stream_view_type = "NEW_IMAGE"

  attribute {
    name = "image_name"
    type = "S"
  }
}
resource "aws_iam_role" "lambda_role" {

  name = "lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Action = "sts:AssumeRole"

        Effect = "Allow"

        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_lambda_function" "image_ingestion" {

  function_name = "image_ingestion"

  filename = "lambda1.zip"
   source_code_hash = filebase64sha256("lambda1.zip")
   handler = "lambda_function.lambda_handler"

  runtime = "python3.12"

  role = aws_iam_role.lambda_role.arn

}

resource "aws_lambda_event_source_mapping" "stream_trigger" {

  event_source_arn = aws_dynamodb_table.images.stream_arn

  function_name = aws_lambda_function.stream_processor.arn

  starting_position = "LATEST"

}

resource "aws_api_gateway_rest_api" "image_api" {

  name = "image-api"

}

resource "aws_api_gateway_resource" "image_url" {

  rest_api_id = aws_api_gateway_rest_api.image_api.id

  parent_id = aws_api_gateway_rest_api.image_api.root_resource_id

  path_part = "image_url"

}

resource "aws_api_gateway_resource" "get_image" {

  rest_api_id = aws_api_gateway_rest_api.image_api.id

  parent_id = aws_api_gateway_rest_api.image_api.root_resource_id

  path_part = "get-image"

}

resource "aws_api_gateway_method" "image_url_method" {

  rest_api_id = aws_api_gateway_rest_api.image_api.id

  resource_id = aws_api_gateway_resource.image_url.id

  http_method = "POST"

  authorization = "NONE"

}

resource "aws_api_gateway_integration" "image_url_integration" {

  rest_api_id = aws_api_gateway_rest_api.image_api.id

  resource_id = aws_api_gateway_resource.image_url.id

  http_method = aws_api_gateway_method.image_url_method.http_method

  integration_http_method = "POST"

  type = "AWS_PROXY"

  uri = aws_lambda_function.image_ingestion.invoke_arn

}

resource "aws_api_gateway_method" "get_image_method" {

  rest_api_id = aws_api_gateway_rest_api.image_api.id

  resource_id = aws_api_gateway_resource.get_image.id

  http_method = "GET"

  authorization = "NONE"

}

resource "aws_api_gateway_integration" "get_image_integration" {

  rest_api_id = aws_api_gateway_rest_api.image_api.id

  resource_id = aws_api_gateway_resource.get_image.id

  http_method = aws_api_gateway_method.get_image_method.http_method

  integration_http_method = "POST"

  type = "AWS_PROXY"

  uri = aws_lambda_function.image_retrieval.invoke_arn

}

resource "aws_api_gateway_deployment" "deploy" {

  depends_on = [
    aws_api_gateway_integration.image_url_integration,
    aws_api_gateway_integration.get_image_integration
  ]

  rest_api_id = aws_api_gateway_rest_api.image_api.id

 

}

resource "aws_api_gateway_stage" "prod" {

 stage_name = "prod"

 rest_api_id = aws_api_gateway_rest_api.image_api.id

 deployment_id = aws_api_gateway_deployment.deploy.id

}

resource "aws_lambda_function" "stream_processor" {

 function_name = "stream_processor"

 filename = "lambda2.zip"
 source_code_hash = filebase64sha256("lambda2.zip")

 handler = "lambda_function.lambda_handler"

 runtime = "python3.12"

 role = aws_iam_role.lambda_role.arn
 timeout = 30

}

resource "aws_iam_role_policy" "lambda_stream_policy" {

 name = "lambda-stream-policy"

 role = aws_iam_role.lambda_role.id

 policy = jsonencode({

   Version = "2012-10-17"

   Statement = [

     {
       Effect = "Allow"

       Action = [
         "dynamodb:GetRecords",
         "dynamodb:GetShardIterator",
         "dynamodb:DescribeStream",
         "dynamodb:ListStreams"
       ]

       Resource = aws_dynamodb_table.images.stream_arn
     }

   ]
 })

}

resource "aws_iam_role_policy" "lambda_dynamodb_policy" {

 name = "lambda-dynamodb-policy"

 role = aws_iam_role.lambda_role.id

 policy = jsonencode({

   Version = "2012-10-17"

   Statement = [

     {
       Effect = "Allow"

       Action = [
         "dynamodb:PutItem"
       ]

       Resource = aws_dynamodb_table.images.arn
     }

   ]
 })

}

resource "aws_lambda_function" "image_retrieval" {

 function_name = "image_retrieval"

 filename = "lambda3.zip"
 source_code_hash = filebase64sha256("lambda3.zip")

 handler = "lambda_function.lambda_handler"

 runtime = "python3.12"

 role = aws_iam_role.lambda_role.arn

}

resource "aws_lambda_permission" "allow_api_image_url" {

 statement_id = "AllowExecutionFromAPIGateway1"

 action = "lambda:InvokeFunction"

 function_name = aws_lambda_function.image_ingestion.function_name

 principal = "apigateway.amazonaws.com"

 source_arn = "${aws_api_gateway_rest_api.image_api.execution_arn}/*/*"

}

resource "aws_lambda_permission" "allow_api_get_image" {

 statement_id = "AllowExecutionFromAPIGateway2"

 action = "lambda:InvokeFunction"

 function_name = aws_lambda_function.image_retrieval.function_name

 principal = "apigateway.amazonaws.com"

 source_arn = "${aws_api_gateway_rest_api.image_api.execution_arn}/*/*"

}

resource "aws_iam_role_policy" "lambda_s3_policy" {

 name = "lambda-s3-policy"

 role = aws_iam_role.lambda_role.id

 policy = jsonencode({

   Version = "2012-10-17"

   Statement = [
     {
       Effect = "Allow"

       Action = [
         "s3:PutObject"
       ]

       Resource = "${aws_s3_bucket.images.arn}/*"
     }
   ]
 })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {

 role = aws_iam_role.lambda_role.name

 policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"

}
