package handlers

import (
	"context"
	"encoding/json"
	"log"
	"net/http"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-xray-sdk-go/xray"
	"github.com/betonr/lambda-observability/app-order/internal/models"
	"github.com/betonr/lambda-observability/app-order/internal/services"
)

func OrderHandler(ctx context.Context, req events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	// start trace
	ctx, seg := xray.BeginSegment(ctx, "HandleOrder")
	defer seg.Close(nil)

	// Parse request body
	var order models.Order
	if err := json.Unmarshal([]byte(req.Body), &order); err != nil {
		log.Printf(`{"level":"error","msg":"invalid request body","error":"%v"}`, err)
		return events.APIGatewayProxyResponse{
			StatusCode: http.StatusBadRequest,
			Body:       "Invalid body",
		}, nil
	}

	log.Printf(`{"level":"info","msg":"received order","order_id":"%s","product":"%s","quantity":%d}`,
		order.ID, order.Product, order.Quantity)

	// simulate processing order
	err := services.ProcessOrder(ctx, order)
	if err != nil {
		log.Printf(`{"level":"error","msg":"processing error","error":"%v"}`, err)
		return events.APIGatewayProxyResponse{
			StatusCode: http.StatusInternalServerError,
			Body:       "Failed to process order",
		}, nil
	}

	return events.APIGatewayProxyResponse{
		StatusCode: http.StatusOK,
		Body:       "Order processed successfully",
	}, nil
}
