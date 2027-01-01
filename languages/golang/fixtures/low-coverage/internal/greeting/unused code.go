package greeting

func Farewell(name string) string {
	if name == "" {
		return "goodbye"
	}

	return "goodbye " + name
}
