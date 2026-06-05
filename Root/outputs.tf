output "website_url" {
  value = "https://${module.cdn.main_distribution_dns}"
}