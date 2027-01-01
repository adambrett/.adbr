source "null" "fixture" {
  communicator = "none"
}

build {
  sources = ["source.null.fixture"]

  post-processor "manifest" {
    output = "manifest.json"
  }
}
