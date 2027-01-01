package greeting_test

import (
	"testing"

	"github.com/stretchr/testify/require"

	"example.org/fixture/internal/greeting"
)

func TestMessage_ReturnsGreeting(t *testing.T) {
	// Given
	const expected = "hello"

	// When
	message := greeting.Message("")

	// Then
	require.Equal(t, expected, message)
}
