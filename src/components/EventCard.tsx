import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import type { Event } from '../types/db';

interface EventCardProps {
  event: Event;
  onPress?: () => void;
}

export function EventCard({ event, onPress }: EventCardProps) {
  const locationLabel = [event.venue_name, event.city, event.country].filter(Boolean).join(', ');

  return (
    <Pressable onPress={onPress} style={styles.card}>
      <View style={styles.row}>
        <Text style={styles.title}>{event.name}</Text>
        <Text style={styles.badge}>{event.status.toUpperCase()}</Text>
      </View>
      <Text style={styles.meta}>{event.promotion?.name ?? 'Unknown promotion'}</Text>
      <Text style={styles.meta}>{new Date(event.start_time).toLocaleString()}</Text>
      {locationLabel ? <Text style={styles.meta}>{locationLabel}</Text> : null}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: '#111827',
    borderColor: '#1f2937',
    borderWidth: 1,
    borderRadius: 12,
    padding: 12,
    marginBottom: 10
  },
  row: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', gap: 8 },
  title: { color: '#f8fafc', fontWeight: '700', flex: 1 },
  badge: { color: '#38bdf8', fontSize: 11, fontWeight: '700' },
  meta: { color: '#94a3b8', marginTop: 4 }
});
