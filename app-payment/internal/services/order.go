package services

import (
	"context"
	"errors"
	"math/rand"
	"time"

	"github.com/aws/aws-xray-sdk-go/xray"
	"github.com/betonr/lambda-observability/app-payment/internal/models"
)

func ProcessOrder(ctx context.Context, order models.Order) error {
	ctx, seg := xray.BeginSubsegment(ctx, "processOrder")
	defer seg.Close(nil)

	// Simula dependência lenta
	time.Sleep(time.Duration(rand.Intn(300)+100) * time.Millisecond)

	// Simula erro aleatório
	if rand.Float64() < 0.2 {
		return errors.New("simulated processing error")
	}

	return nil
}
