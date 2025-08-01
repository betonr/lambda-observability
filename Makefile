LAMBDA1_NAME=app-order/bootstrap
LAMBDA2_NAME=app-payment/bootstrap
ZIP1_FILE=terraform/app-order-lambda.zip
ZIP2_FILE=terraform/app-payment-lambda.zip
TF_DIR=terraform

build:
	@echo "🔨 Building Lambda 1..."
	GOOS=linux GOARCH=amd64 go build -tags lambda.norpc -o $(LAMBDA1_NAME) app-order/cmd/main.go
	@echo "🔨 Building Lambda 2..."
	GOOS=linux GOARCH=amd64 go build -tags lambda.norpc -o $(LAMBDA2_NAME) app-payment/cmd/main.go

package: build
	@echo "📦 Packaging Lambdas..."
	zip -j $(ZIP1_FILE) $(LAMBDA1_NAME)
	zip -j $(ZIP2_FILE) $(LAMBDA2_NAME)

deploy: package
	@echo "🚀 Deploying with Terraform..."
	cd $(TF_DIR) && terraform init -input=false && terraform apply -auto-approve

destroy:
	@echo "🚀 Destroying with Terraform..."
	cd $(TF_DIR) && terraform destroy -auto-approve	

clean:
	@echo "🧹 Cleaning up..."
	rm -f $(LAMBDA1_NAME) $(LAMBDA2_NAME)
	rm -f $(ZIP1_FILE) $(ZIP2_FILE)

rebuild: clean deploy