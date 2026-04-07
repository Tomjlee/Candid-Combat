import React, { useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, ScrollView, StyleSheet, Text, TextInput, View } from 'react-native';
import type { EventDetailProps } from '../navigation/types';
import { Screen } from '../components/Screen';
import { useEventComments } from '../hooks/useEventComments';
import { CommentList } from '../components/comments/CommentList';
import { FollowButton } from '../components/FollowButton';
import { followsService } from '../services/followsService';
import { moderationService } from '../services/moderationService';
import { authService } from '../services/authService';
import { useEventDetails } from '../hooks/useEventDetails';

export function EventDetailScreen({ route }: EventDetailProps) {
  const eventId = route.params.eventId;
  const [draft, setDraft] = useState('');
  const [userId, setUserId] = useState<string | null>(null);
  const [isFollowing, setIsFollowing] = useState(false);
  const { data, isLoading } = useEventDetails(eventId);
  const { comments, loading: commentsLoading, loadMore, createComment } = useEventComments(eventId);
  const event = data?.event ?? null;
  const bouts = data?.bouts ?? [];
  const updates = data?.updates ?? [];

  useEffect(() => {
    (async () => {
      const session = await authService.getSession();
      const currentUserId = session?.user?.id ?? null;
      setUserId(currentUserId);

      if (currentUserId) {
        const following = await followsService.isFollowing(eventId, currentUserId);
        setIsFollowing(following);
      }
    })();
  }, [eventId]);

  if (isLoading || !event) {
    return (
      <Screen>
        <ActivityIndicator color="#38bdf8" style={styles.loading} />
      </Screen>
    );
  }

  const onToggleFollow = async () => {
    if (!userId) return;
    if (isFollowing) {
      await followsService.unfollowEvent(eventId, userId);
      setIsFollowing(false);
    } else {
      await followsService.followEvent(eventId, userId);
      setIsFollowing(true);
    }
  };

  const onSendComment = async () => {
    if (!userId || !draft.trim()) return;
    await createComment(draft.trim(), userId);
    setDraft('');
  };

  const onQuickReport = async () => {
    if (!userId || comments.length === 0) return;
    await moderationService.reportComment(comments[0].id, userId, 'abuse', 'Quick report from event screen');
  };

  return (
    <Screen>
      <ScrollView>
        <Text style={styles.title}>{event.name}</Text>
        <Text style={styles.meta}>{event.promotion?.name ?? 'Unknown promotion'}</Text>
        <Text style={styles.meta}>{new Date(event.start_time).toLocaleString()}</Text>

        {userId ? <FollowButton isFollowing={isFollowing} onPress={onToggleFollow} /> : null}

        <Text style={styles.sectionTitle}>Bouts</Text>
        {bouts.map(bout => (
          <View key={bout.id} style={styles.card}>
            <Text style={styles.cardTitle}>
              {bout.fighter_red?.full_name ?? 'TBD'} vs {bout.fighter_blue?.full_name ?? 'TBD'}
            </Text>
            <Text style={styles.cardMeta}>{bout.weight_class ?? 'Open Weight'}</Text>
            <Text style={styles.cardMeta}>Status: {bout.status}</Text>
          </View>
        ))}

        <Text style={styles.sectionTitle}>Live Updates</Text>
        {updates.map(update => (
          <View key={update.id} style={styles.card}>
            <Text style={styles.cardMeta}>{new Date(update.provider_timestamp ?? update.created_at).toLocaleTimeString()}</Text>
            <Text style={styles.cardTitle}>{update.body}</Text>
          </View>
        ))}

        {/* TODO(sports-api): Sync this live timeline with official play-by-play feed/webhooks. */}

        <Text style={styles.sectionTitle}>Comments</Text>
        <View style={styles.commentComposer}>
          <TextInput
            value={draft}
            onChangeText={setDraft}
            style={styles.input}
            placeholder="Add your comment"
            placeholderTextColor="#64748b"
            editable={Boolean(userId)}
          />
          <Pressable onPress={onSendComment} style={styles.primaryButton}>
            <Text style={styles.primaryButtonText}>Post</Text>
          </Pressable>
        </View>

        <CommentList comments={comments} loading={commentsLoading} onLoadMore={loadMore} />

        <Pressable onPress={onQuickReport} style={styles.secondaryButton}>
          <Text style={styles.secondaryText}>Report latest comment (demo)</Text>
        </Pressable>
      </ScrollView>
    </Screen>
  );
}

const styles = StyleSheet.create({
  loading: { marginTop: 24 },
  title: { color: '#f8fafc', fontSize: 24, fontWeight: '800' },
  meta: { color: '#94a3b8', marginTop: 3 },
  sectionTitle: { color: '#e2e8f0', fontSize: 18, fontWeight: '700', marginTop: 16, marginBottom: 8 },
  card: {
    backgroundColor: '#111827',
    borderWidth: 1,
    borderColor: '#1f2937',
    borderRadius: 10,
    padding: 10,
    marginBottom: 8
  },
  cardTitle: { color: '#e2e8f0', fontWeight: '600' },
  cardMeta: { color: '#94a3b8', marginTop: 3 },
  commentComposer: { flexDirection: 'row', gap: 8, alignItems: 'center', marginBottom: 10 },
  input: {
    flex: 1,
    borderColor: '#1e293b',
    borderWidth: 1,
    borderRadius: 8,
    paddingHorizontal: 10,
    paddingVertical: 8,
    color: '#f8fafc',
    backgroundColor: '#0f172a'
  },
  primaryButton: { backgroundColor: '#2563eb', borderRadius: 8, paddingHorizontal: 12, paddingVertical: 10 },
  primaryButtonText: { color: '#f8fafc', fontWeight: '700' },
  secondaryButton: { paddingVertical: 10 },
  secondaryText: { color: '#f59e0b' }
});
