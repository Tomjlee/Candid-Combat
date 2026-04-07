import React, { useState } from 'react';
import { Alert, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { Screen } from '../components/Screen';
import { authService } from '../services/authService';

export function AuthScreen() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [username, setUsername] = useState('');

  const onSignIn = async () => {
    try {
      await authService.signIn(email.trim(), password);
      Alert.alert('Success', 'Signed in successfully.');
    } catch (error: any) {
      Alert.alert('Sign in failed', error.message ?? 'Unknown error');
    }
  };

  const onSignUp = async () => {
    try {
      await authService.signUp(email.trim(), password, username.trim());
      Alert.alert('Success', 'Account created. Check your inbox for confirmation email.');
    } catch (error: any) {
      Alert.alert('Sign up failed', error.message ?? 'Unknown error');
    }
  };

  return (
    <Screen>
      <View style={styles.form}>
        <Text style={styles.title}>Join Candid Combat</Text>
        <TextInput
          value={username}
          onChangeText={setUsername}
          placeholder="Username"
          placeholderTextColor="#64748b"
          style={styles.input}
        />
        <TextInput
          value={email}
          onChangeText={setEmail}
          placeholder="Email"
          placeholderTextColor="#64748b"
          autoCapitalize="none"
          keyboardType="email-address"
          style={styles.input}
        />
        <TextInput
          value={password}
          onChangeText={setPassword}
          placeholder="Password"
          placeholderTextColor="#64748b"
          secureTextEntry
          style={styles.input}
        />

        <Pressable style={styles.primaryButton} onPress={onSignIn}>
          <Text style={styles.primaryText}>Sign In</Text>
        </Pressable>

        <Pressable style={styles.secondaryButton} onPress={onSignUp}>
          <Text style={styles.secondaryText}>Create Account</Text>
        </Pressable>
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  form: { flex: 1, justifyContent: 'center' },
  title: { color: '#f8fafc', fontSize: 24, fontWeight: '800', marginBottom: 12 },
  input: {
    borderColor: '#1e293b',
    borderWidth: 1,
    borderRadius: 10,
    marginBottom: 10,
    paddingHorizontal: 12,
    paddingVertical: 10,
    color: '#e2e8f0',
    backgroundColor: '#0f172a'
  },
  primaryButton: {
    backgroundColor: '#2563eb',
    paddingVertical: 11,
    borderRadius: 10,
    alignItems: 'center',
    marginBottom: 10
  },
  primaryText: { color: '#f8fafc', fontWeight: '700' },
  secondaryButton: {
    borderColor: '#334155',
    borderWidth: 1,
    paddingVertical: 11,
    borderRadius: 10,
    alignItems: 'center'
  },
  secondaryText: { color: '#cbd5e1', fontWeight: '700' }
});
