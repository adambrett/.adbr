package greeting_test

import (
	"testing"

	"github.com/stretchr/testify/require"
)

func TestMessage_Fails(t *testing.T) {
	require.Fail(t, "unit failure")
}
