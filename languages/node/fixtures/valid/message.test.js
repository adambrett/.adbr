const test = require('node:test')
const assert = require('node:assert/strict')
const message = require('./message')

test('greets the caller', () => {
  // Given
  const expected = 'hello'

  // When
  const greeting = message()

  // Then
  assert.equal(greeting, expected)
})
