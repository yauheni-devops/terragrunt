include "root" {
  path = find_in_parent_folders()
}

terraform {
  # Считаем внимательно: раз, два, три, четыре.
  source = "../../../../terraform/modules/s3"
}

# --- ВОТ ОДИН ЕДИНСТВЕННЫЙ БЛОК INPUTS ---
inputs = {
  bucket_name = "media-bucket-yauheni-filiuta-dev"
}