import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import type { Comment } from '../../types/db';

export function CommentItem({ comment }: { comment: Comment }) {
  return (
    <View style={styles.item}>
      <Text style={styles.author}>{comment.profile?.username ?? 'Fan'}</Text>
      <Text style={styles.body}>{comment.body}</Text>
      <Text style={styles.time}>{new Date(comment.created_at).toLocaleTimeString()}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  item: {
    backgroundColor: '#0f172a',
    borderColor: '#1e293b',
    borderWidth: 1,
    borderRadius: 10,
    padding: 10,
    marginBottom: 8
  },
  author: { color: '#38bdf8', fontWeight: '700', marginBottom: 4 },
  body: { color: '#e2e8f0' },
  time: { color: '#64748b', marginTop: 4, fontSize: 12 }
});
