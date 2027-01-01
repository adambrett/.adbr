//go:build e2e

package e2e_test

import (
	"testing"

	"github.com/stretchr/testify/require"
)

func TestCommand_Fails(t *testing.T) {
	require.Fail(t, "functional failure")
}
