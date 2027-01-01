package greeting

// Message greets name, or returns "hello" when name is empty.
func Message(name string) string {
	if name == "" {
		return "hello"
	}

	return "hello " + name
}
