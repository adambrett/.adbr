import { Text } from 'react-native'

export default function App(name?: string) {
  if (name) {
    return <Text>Hello {name}</Text>
  }
  return <Text>Hello</Text>
}
