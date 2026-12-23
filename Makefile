ENV ?= dev

init:
	terraform init -backend-config=environments/$(ENV).backend.hcl

plan:
	terraform plan -var-file=environments/$(ENV).tfvars -out=$(ENV).tfplan

apply:
	terraform apply $(ENV).tfplan

check:
	terraform fmt -check -recursive && terraform validate && tflint --recursive

destroy:
	terraform destroy -var-file=environments/$(ENV).tfvars
