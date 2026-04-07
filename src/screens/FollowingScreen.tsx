import React, { useEffect, useState } from 'react';
import { ActivityIndicator, ScrollView, StyleSheet, Text } from 'react-native';
import { Screen } from '../components/Screen';
import { EventCard } from '../components/EventCard';
import { followsService } from '../services/followsService';
import { authService } from '../services/authService';
import type { Event } from '../types/db';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RootStackParamList } from '../navigation/types';

export function FollowingScreen() {
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const [loading, setLoading] = useState(true);
  const [events, setEvents] = useState<Event[]>([]);

  useEffect(() => {
    (async () => {
      const session = await authService.getSession();
      const userId = session?.user?.id;
      if (!userId) {
        setLoading(false);
        return;
      }
      const followed = await followsService.getFollowedEvents(userId);
      setEvents(followed);
      setLoading(false);
    })();
  }, []);

  if (loading) {
    return (
      <Screen>
        <ActivityIndicator color="#38bdf8" style={styles.loading} />
      </Screen>
    );
  }

  return (
    <Screen>
      <ScrollView>
        <Text style={styles.title}>Following</Text>
        {events.length === 0 ? <Text style={styles.empty}>Follow events from the event detail page.</Text> : null}
        {events.map(event => (
          <EventCard key={event.id} event={event} onPress={() => navigation.navigate('EventDetail', { eventId: event.id })} />
        ))}
      </ScrollView>
    </Screen>
  );
}

const styles = StyleSheet.create({
  loading: { marginTop: 24 },
  title: { color: '#f8fafc', fontSize: 22, fontWeight: '700', marginBottom: 10 },
  empty: { color: '#94a3b8' }
});
