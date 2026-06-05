# Define the region for the project and the child modules that will be used

module "storage" {
    source = "../Modules/Storage"

    s3_bucket_main = var.s3_bucket_main
}

module "cdn" {
    source = "../Modules/CDN"

    main_bucket_regional_dns = module.storage.main_bucket_regional_dns
}

module "alarms" {
    source = "../Modules/Alarms"

    main_distribution_id = module.cdn.main_distribution_id
    email_address = var.email_address

}

module "policies" {
    source = "../Modules/Policies"

    main_distribution_arn = module.cdn.main_distribution_arn

    main_bucket_id = module.storage.main_bucket_id
    main_bucket_arn = module.storage.main_bucket_arn
}
