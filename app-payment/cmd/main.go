package main

import (
	"bytes"
	"context"
	"io"
	"log"
	"net/http"
	"os"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-xray-sdk-go/xray"

	"github.com/betonr/lambda-observability/app-payment/internal/handlers"
)

func initLambda() {
	// Initialize X-Ray SDK
	xray.Configure(xray.Config{
		LogLevel:       "info",
		ServiceVersion: "1.0.0",
	})

	lambda.Start(handlers.PaymentHandler)
}

func initRestAPI() {
	log.Println("🔧 Running payment locally on :8081")
	http.HandleFunc("/payment", func(w http.ResponseWriter, r *http.Request) {
		var body bytes.Buffer
		r.Body = http.MaxBytesReader(w, r.Body, 1<<20)
		io.Copy(&body, r.Body)

		event := events.APIGatewayProxyRequest{
			Body: body.String(),
		}

		resp, _ := handlers.PaymentHandler(context.Background(), event)
		w.WriteHeader(resp.StatusCode)
		w.Write([]byte(resp.Body))
	})
	log.Fatal(http.ListenAndServe(":8081", nil))
}

func main() {
	if os.Getenv("LOCAL") == "true" {
		initRestAPI()

	} else {
		initLambda()
	}
}
