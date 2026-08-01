variable "subnets_map" {
  type = map(object({
    cidr_block = string
    az         = string
    public = bool
  }))

  default = {
    "public-subnet-1" = {
      cidr_block = "10.0.0.0/24"
      az         = "us-east-1a"
      public     = true
    }
    "public-subnet-2" = {
      cidr_block = "10.0.1.0/24"
      az         = "us-east-1b"
      public     = true
    }
  }
}




