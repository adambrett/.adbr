from sample import greet


def test_greeting() -> None:
    # Given
    name = "Adam"

    # When
    greeting = greet(name)

    # Then
    assert greeting == "Hello Adam"
