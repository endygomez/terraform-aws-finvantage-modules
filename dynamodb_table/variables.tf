variable "table_name" {
  description = "Name of the DynamoDB table"
  type        = string
}

variable "hash_key_name" {
  description = "Hash key name"
  type        = string
}

variable "hash_key_type" {
  description = "Hash key type (S, N, B)"
  type        = string
  default     = "S"

  validation {
    condition     = contains(["S", "N", "B"], var.hash_key_type)
    error_message = "Hash key type must be S, N, or B."
  }
}
