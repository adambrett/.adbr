# Variables
override LINT_CONFIG_DIR := .adbr
override undefine ADBR_LANGUAGES
ADBR_LANGUAGES :=

include .adbr/make/preamble.mk
include .adbr/make/targets.mk
include .adbr/make/*/*.mk
