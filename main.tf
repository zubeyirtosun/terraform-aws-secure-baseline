module "network" {
  source  = "./modules/network"
  project = var.project
}

module "storage" {
  source  = "./modules/storage"
  project = var.project
}

module "iam" {
  source     = "./modules/iam"
  project    = var.project
  bucket_arn = module.storage.bucket_arn
}