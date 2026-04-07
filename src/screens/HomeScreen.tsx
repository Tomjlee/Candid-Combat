import React from 'react';
import { ActivityIndicator, ScrollView, StyleSheet, Text } from 'react-native';
import { Screen } from '../components/Screen';
import { SectionHeader } from '../components/SectionHeader';
import { EventCard } from '../components/EventCard';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RootStackParamList } from '../navigation/types';
import { useLiveEvents } from '../hooks/useLiveEvents';

export function HomeScreen() {
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const { data, isLoading, isError } = useLiveEvents();
  const liveEvents = data?.liveEvents ?? [];
  const upcomingEvents = data?.upcomingEvents ?? [];
  const recentResults = data?.recentResults ?? [];

  const openEvent = (eventId: string) => navigation.navigate('EventDetail', { eventId });

  if (isLoading) {
    return (
      <Screen>
        <ActivityIndicator color="#38bdf8" style={styles.loading} />
      </Screen>
    );
  }

  return (
    <Screen>
      <ScrollView>
        {isError ? <Text style={styles.empty}>Could not load events right now.</Text> : null}
        <SectionHeader title="Live Events" />
        {liveEvents.length ? liveEvents.map(event => <EventCard key={event.id} event={event} onPress={() => openEvent(event.id)} />) : <Text style={styles.empty}>No live events now.</Text>}

        <SectionHeader title="Upcoming Events" />
        {upcomingEvents.map(event => (
          <EventCard key={event.id} event={event} onPress={() => openEvent(event.id)} />
        ))}

        <SectionHeader title="Recent Results" />
        {recentResults.map(event => (
          <EventCard key={event.id} event={event} onPress={() => openEvent(event.id)} />
        ))}

        {/* TODO(sports-api): Replace seeded event lists with real sports data provider ingestion jobs. */}
      </ScrollView>
    </Screen>
  );
}

const styles = StyleSheet.create({
  loading: { marginTop: 24 },
  empty: { color: '#94a3b8', marginBottom: 8 }
});
