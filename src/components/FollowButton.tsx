import React from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';

interface FollowButtonProps {
  isFollowing: boolean;
  disabled?: boolean;
  onPress: () => void;
}

export function FollowButton({ isFollowing, disabled, onPress }: FollowButtonProps) {
  return (
    <Pressable disabled={disabled} onPress={onPress} style={[styles.button, isFollowing && styles.buttonActive]}>
      <Text style={styles.buttonText}>{isFollowing ? 'Following' : 'Follow Event'}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  button: {
    backgroundColor: '#2563eb',
    borderRadius: 10,
    paddingVertical: 10,
    paddingHorizontal: 14,
    alignItems: 'center'
  },
  buttonActive: { backgroundColor: '#0ea5e9' },
  buttonText: { color: '#f8fafc', fontWeight: '700' }
});
