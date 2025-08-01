package services

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"math/rand"
	"net/http"
	"os"

	"github.com/aws/aws-xray-sdk-go/xray"
	"github.com/betonr/lambda-observability/app-order/internal/models"
)

func callPaymentAPI(ctx context.Context, order models.Order) error {
	ctx, seg := xray.BeginSubsegment(ctx, "callPaymentAPI")
	defer seg.Close(nil)

	client := xray.Client(&http.Client{}) // Wrap para tracing
	body, _ := json.Marshal(order)
	req, _ := http.NewRequestWithContext(ctx, "POST", os.Getenv("PAYMENT_API_URL"), bytes.NewBuffer(body))
	req.Header.Set("Content-Type", "application/json")

	// Propagation context to xray
	resp, err := client.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	if resp.StatusCode != 200 {
		return fmt.Errorf("payment API returned %d", resp.StatusCode)
	}
	return nil
}

func ProcessOrder(ctx context.Context, order models.Order) error {
	ctx, seg := xray.BeginSubsegment(ctx, "processOrder")
	defer seg.Close(nil)

	// Simulate a call to an external payment API
	error := callPaymentAPI(ctx, order)
	if error != nil {
		seg.AddError(error)
		return fmt.Errorf("failed to call Payment API: %w", error)
	}

	// Simula erro aleatório
	if rand.Float64() < 0.5 {
		return errors.New("simulated processing error")
	}

	return nil
}
