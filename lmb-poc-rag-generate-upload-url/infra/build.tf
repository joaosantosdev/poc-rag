# Compila o TypeScript da Lambda (lambda/src -> lambda/dist) antes de gerar o zip.
# Roda de novo sempre que o código, as dependências ou o tsconfig mudarem.
resource "terraform_data" "lmb_poc_rag_generate_upload_url_build" {
  triggers_replace = {
    src      = sha1(join("", [for f in sort(fileset(local.lambda_dir, "src/**")) : filesha1("${local.lambda_dir}/${f}")]))
    package  = filesha1("${local.lambda_dir}/package.json")
    lock     = filesha1("${local.lambda_dir}/package-lock.json")
    tsconfig = filesha1("${local.lambda_dir}/tsconfig.json")
  }

  provisioner "local-exec" {
    working_dir = local.lambda_dir
    command     = "npm ci --no-fund --no-audit && npm run build"
  }
}
