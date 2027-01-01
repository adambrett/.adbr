import { expect, test } from '@jest/globals'
import App from './App'

test('greets the caller', () => {
  // Given
  const greeting = 'Hello'

  // When
  const message = App()

  // Then
  expect(message.props.children).toBe(greeting)
})
