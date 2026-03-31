# -------------------------------------------------------
# S3 BUCKET (Private)
# -------------------------------------------------------
resource "aws_s3_bucket" "website" {       # <-- REQUIRED: do not remove this
  bucket = var.bucket_name

  tags = {
    Name        = var.bucket_name
    Environment = var.environment
  }
}

# Encryption at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "website" {
  bucket = aws_s3_bucket.website.id        # reference the resource, not the variable

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block ALL public access — bucket stays private
resource "aws_s3_bucket_public_access_block" "website" {
  bucket = aws_s3_bucket.website.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable versioning (optional but good practice)
resource "aws_s3_bucket_versioning" "website" {
  bucket = aws_s3_bucket.website.id
  versioning_configuration {
    status = "Enabled"
  }
}

# -------------------------------------------------------
# CLOUDFRONT ORIGIN ACCESS CONTROL (OAC)
# OAC is the modern way (replaces old OAI method)
# -------------------------------------------------------
resource "aws_cloudfront_origin_access_control" "website" {
  name                              = "${var.bucket_name}-oac"
  description                       = "OAC for ${var.bucket_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# -------------------------------------------------------
# CLOUDFRONT DISTRIBUTION
# price_class = PriceClass_100 → cheapest option
# Only uses US, Canada, Europe edge locations
# -------------------------------------------------------
resource "aws_cloudfront_distribution" "website" {
  enabled             = true
  default_root_object = "index.html"
  comment             = "CloudFront for ${var.bucket_name}"
 
  # --- Origin: point to S3 bucket ---
  origin {
    domain_name              = aws_s3_bucket.website.bucket_regional_domain_name
    origin_id                = "S3-${var.bucket_name}"
    origin_access_control_id = aws_cloudfront_origin_access_control.website.id
  }

  # --- Default Cache Behavior ---
  default_cache_behavior {
    target_origin_id       = "S3-${var.bucket_name}"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    min_ttl     = 0
    default_ttl = 3600
    max_ttl     = 86400
  }

  # --- Geo restriction: none (serve globally) ---
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # --- SSL: use default CloudFront certificate (free) ---
  viewer_certificate {
    cloudfront_default_certificate = true
  }

  depends_on = [aws_s3_bucket_public_access_block.website]

  tags = {
    Name        = "${var.bucket_name}-cdn"
    Environment = var.environment
  }
}

# -------------------------------------------------------
# S3 BUCKET POLICY — AUTO UPDATED
# Allows ONLY CloudFront (via OAC) to read from S3
# -------------------------------------------------------
resource "aws_s3_bucket_policy" "website" {
  bucket = aws_s3_bucket.website.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.website.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.website.arn
          }
        }
      }
    ]
  })

  depends_on = [
    aws_s3_bucket_public_access_block.website,
    aws_cloudfront_distribution.website,
    aws_cloudfront_origin_access_control.website
  ]
}