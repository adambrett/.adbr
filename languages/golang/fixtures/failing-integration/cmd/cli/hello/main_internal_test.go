//go:build integration

package main

import (
	"testing"

	"github.com/stretchr/testify/require"
)

// Exercise the command entry point in-process so its output is checked under coverage.
func TestRun(t *testing.T) {
	// Given
	const expected = "wrong greeting\n"

	// When
	output := run()

	// Then
	require.Equal(t, expected, output)
}
