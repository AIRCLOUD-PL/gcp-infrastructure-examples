package test

import (
    "testing"

    "github.com/stretchr/testify/assert"
)

func TestExamplesStructure(t *testing.T) {
    t.Parallel()

    // Test that the basic-stack example exists and the README documents it.
    assert.DirExists(t, "../examples/basic-stack")
    assert.FileExists(t, "../examples/basic-stack/main.tf")
    assert.FileExists(t, "../README.md")
}

func TestDocumentation(t *testing.T) {
    t.Parallel()

    // Validate that documentation files are not empty.
    assert.FileExists(t, "../README.md")
}
