import React from 'react';
import { StyleSheet, Text, View } from 'react-native';

export function SectionHeader({ title }: { title: string }) {
  return (
    <View style={styles.wrapper}>
      <Text style={styles.title}>{title}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  wrapper: { marginTop: 14, marginBottom: 8 },
  title: { color: '#e2e8f0', fontSize: 18, fontWeight: '700' }
});
