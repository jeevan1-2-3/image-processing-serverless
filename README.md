# AWS Serverless Image Processing Pipeline

## 📌 Project Overview
This project implements an event-driven serverless architecture using AWS services. It automatically processes image URLs and stores images in S3 using DynamoDB Streams and AWS Lambda.

---

## 🏗️ Architecture

API Gateway → Lambda (Ingestion) → DynamoDB → Streams → Lambda (Processor) → S3  
→ Lambda (Retrieval) → API Gateway

---

## ⚙️ Technologies Used

- AWS Lambda
- API Gateway
- DynamoDB
- DynamoDB Streams
- Amazon S3
- Terraform (for automation)
- Python (boto3)

---

## 🚀 Features

- Upload image URL via API
- Store metadata in DynamoDB
- Automatically process using DynamoDB Streams
- Download and store images in S3
- Retrieve image via API (pre-signed URL)

---

## 🧪 How to Test

### 1. Trigger Image Upload
  
```bash
curl -X POST https://<API_ID>/prod/image_url
📂 Project Structure
lambda1/        # Image ingestion
lambda2/        # Stream processor
lambda3/        # Image retrieval
main.tf         # Terraform config
