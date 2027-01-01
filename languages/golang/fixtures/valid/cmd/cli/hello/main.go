package main

import (
	"fmt"

	"example.org/fixture/internal/greeting"
)

func main() {
	fmt.Print(run())
}

func run() string {
	return greeting.Message("world") + "\n"
}
