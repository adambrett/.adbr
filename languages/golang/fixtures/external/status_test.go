//go:build integration || e2e

package main_test

import (
	"os"
	"testing"

	"github.com/stretchr/testify/require"
)

func TestService_ReadsCurrentStatus(t *testing.T) {
	// Given
	path := os.Getenv("SERVICE_STATUS")

	// When
	status, err := os.ReadFile(path)

	// Then
	require.NoError(t, err)
	require.Equal(t, "ready\n", string(status))
}
