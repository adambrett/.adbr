import pytest

from sample import main


def test_output(capsys: pytest.CaptureFixture[str]) -> None:
    main()

    assert capsys.readouterr().out == "Hello world\n"
