package handlers

import (
	"context"
	"encoding/json"
	"log"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-xray-sdk-go/xray"
	"github.com/betonr/lambda-observability/app-payment/internal/models"
)

func PaymentHandler(ctx context.Context, req events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	_, seg := xray.BeginSegment(ctx, "PaymentLambda")
	defer seg.Close(nil)

	var order models.Order
	if err := json.Unmarshal([]byte(req.Body), &order); err != nil {
		log.Printf(`{"level":"error","msg":"invalid request in payment","error":"%v"}`, err)
		return events.APIGatewayProxyResponse{StatusCode: 400, Body: "invalid body"}, nil
	}

	log.Printf(`{"level":"info","msg":"validating order","order_id":"%s"}`, order.ID)

	// valid simulation
	return events.APIGatewayProxyResponse{StatusCode: 200, Body: "OK"}, nil
}
