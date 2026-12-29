variable "name" {
  description = "Prefix for DR resources, e.g. smartcity-dr."
  type        = string
}

variable "replica_bucket_name" {
  description = "Name of the versioned bucket that receives replicated objects from prod."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource the module creates."
  type        = map(string)
  default     = {}
}
