# Timeweb Cloud deploy

Minimal VM deploy for the static onepager.

## Requirements

- Terraform `>= 1.4.4`
- Timeweb Cloud API token in `TWC_TOKEN`
- SSH public key, default: `~/.ssh/id_ed25519.pub`

## Usage

```sh
cd terraform
export TWC_TOKEN=...
terraform init -backend-config=backend.hcl
terraform validate
terraform plan
terraform apply
```

After apply, Terraform prints `site_url`, `server_ipv4`, and `ssh_command`.

To use a domain:

```sh
terraform apply -var='domain_name=example.com' -var='certbot_email=you@example.com'
```

Point the domain `A` record to the printed `server_ipv4`.

The configuration explicitly creates a public floating IPv4 via
`twc_floating_ip.public_ipv4` and attaches it to the server with
`floating_ip_id` during server creation. Timeweb's provider documentation
recommends this path when `cloud_init` needs external network access.

Use the `server_ipv4` output for your domain `A` record. If the server was
first created with IPv6 only, Terraform may need to recreate the server to
attach the floating IPv4 during cloud-init.

## Notes

The site is embedded into cloud-init as base64 and served by nginx. No build step,
JavaScript, database, container runtime, or application server is used.

When `domain_name` is set, cloud-init also runs Certbot with nginx integration
to issue a Let's Encrypt certificate and enable HTTP to HTTPS redirect. Make
sure the domain `A` record points to `server_ipv4` before creating or
recreating the server, otherwise certificate issuance will fail.

Provider source is `tf.timeweb.cloud/timeweb-cloud/timeweb-cloud`, pinned in
`main.tf`. This matches Timeweb's official provider examples and avoids
depending on Terraform Registry provider discovery.

## Remote state

Terraform state is configured for an S3-compatible backend. Create an object
storage bucket in Timeweb, then create `backend.hcl` from the example:

```sh
cp backend.hcl.example backend.hcl
```

Edit `bucket` and `key` if needed. The example uses your Timeweb S3 endpoint:
`https://s3.twcstorage.ru`. Do not commit `backend.hcl`; it may contain
environment-specific values.

Set S3 credentials using standard Terraform/AWS environment variables:

```sh
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
```

To migrate existing local state:

```sh
terraform init -migrate-state -backend-config=backend.hcl
```

Keep the local `terraform.tfstate` backup until you confirm remote state works:

```sh
terraform state list
terraform output
```

## Publish site changes

For normal content edits, you do not need `terraform apply`. Edit `../index.html`
and publish it over SSH:

```sh
../scripts/publish.sh
```

If Terraform output is unavailable locally, pass the server explicitly:

```sh
SERVER_HOST=91.222.238.121 ../scripts/publish.sh
```

The script runs local checks, uploads `index.html`, regenerates
`index.html.gz`, reloads nginx, and smoke-tests HTTPS gzip.
